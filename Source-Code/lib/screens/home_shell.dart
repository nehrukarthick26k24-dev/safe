import 'package:material_ui/material_ui.dart';

import '../models/safe_place.dart';
import '../services/place_repository.dart';
import '../theme/app_theme.dart';
import 'emergency_access_sheet.dart';
import 'explore_screen.dart';
import 'home_dashboard_screen.dart';
import 'place_form_screen.dart';
import 'profile_screen.dart';
import 'saved_places_screen.dart';

class SafeMateShell extends StatefulWidget {
  const SafeMateShell({
    super.key,
    this.repository = const PlaceRepository(),
  });

  final PlaceRepository repository;

  @override
  State<SafeMateShell> createState() => _SafeMateShellState();
}

class _SafeMateShellState extends State<SafeMateShell> {
  List<SafePlace> _places = const [];
  bool _isLoading = true;
  String? _loadError;
  int _selectedTab = 0;
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _loadPlaces();
  }

  Future<void> _loadPlaces() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final places = await widget.repository.load();
      if (!mounted) return;
      setState(() {
        _places = places;
        _isLoading = false;
      });
    } on FormatException {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = 'Saved places could not be loaded because stored data is invalid.';
      });
    } on PlaceStorageException {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = 'Saved places could not be loaded from this device.';
      });
    }
  }

  Future<void> _openForm({SafePlace? place}) async {
    final result = await Navigator.of(context).push<SafePlace>(
      MaterialPageRoute(
        builder: (_) => PlaceFormScreen(place: place),
      ),
    );
    if (result == null || !mounted) return;

    final updatedPlaces = [..._places];
    final existingIndex = updatedPlaces.indexWhere((item) => item.id == result.id);
    if (existingIndex == -1) {
      updatedPlaces.add(result);
    } else {
      updatedPlaces[existingIndex] = result;
    }
    await _savePlaces(updatedPlaces);
  }

  Future<void> _confirmDelete(SafePlace place) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete place?'),
        content: Text('Remove "${place.name}" from SafeMate?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await _savePlaces(_places.where((item) => item.id != place.id).toList());
  }

  Future<void> _savePlaces(List<SafePlace> updatedPlaces) async {
    try {
      await widget.repository.save(updatedPlaces);
      if (!mounted) return;
      setState(() => _places = updatedPlaces);
    } on PlaceStorageException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save your changes. Try again.')),
      );
    }
  }

  void _openExploreCategory(String? category) {
    setState(() {
      _selectedCategory = category;
      _selectedTab = 1;
    });
  }

  Future<void> _showEmergencyAccess() {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const EmergencyAccessSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      HomeDashboardScreen(
        places: _places,
        onAddPlace: () => _openForm(),
        onEditPlace: (place) => _openForm(place: place),
        onExploreCategory: _openExploreCategory,
        onEmergencyAccess: _showEmergencyAccess,
      ),
      ExploreScreen(
        places: _places,
        selectedCategory: _selectedCategory,
        onCategorySelected: (category) => setState(() => _selectedCategory = category),
        onAddPlace: () => _openForm(),
        onEditPlace: (place) => _openForm(place: place),
      ),
      SavedPlacesScreen(
        places: _places,
        onAddPlace: () => _openForm(),
        onEditPlace: (place) => _openForm(place: place),
        onDeletePlace: _confirmDelete,
      ),
      ProfileScreen(onEmergencyAccess: _showEmergencyAccess),
    ];

    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? _LoadError(message: _loadError!, onRetry: _loadPlaces)
              : IndexedStack(index: _selectedTab, children: destinations),
      bottomNavigationBar: _isLoading || _loadError != null
          ? null
          : NavigationBar(
              selectedIndex: _selectedTab,
              onDestinationSelected: (index) => setState(() => _selectedTab = index),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore_rounded),
                  label: 'Explore',
                ),
                NavigationDestination(
                  icon: Icon(Icons.bookmark_border_rounded),
                  selectedIcon: Icon(Icons.bookmark_rounded),
                  label: 'Saved',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'Profile',
                ),
              ],
            ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 40, color: AppTheme.purple),
                const SizedBox(height: 12),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
