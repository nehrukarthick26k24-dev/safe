import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/geo_coordinates.dart';
import '../models/safe_place.dart';
import '../services/device_location_service.dart';
import '../services/map_navigation_service.dart';
import '../services/place_repository.dart';
import '../theme/app_theme.dart';
import 'emergency_information_screen.dart';
import 'explore_screen.dart';
import 'home_dashboard_screen.dart';
import 'place_form_screen.dart';
import 'profile_screen.dart';
import 'saved_places_screen.dart';

class SafeMateShell extends StatefulWidget {
  SafeMateShell({
    super.key,
    PlaceRepository? repository,
    this.locationService = const DeviceLocationService(),
    this.mapNavigationService = const MapNavigationService(),
  }) : repository = repository ?? PlaceRepository();

  final PlaceRepository repository;
  final DeviceLocationService locationService;
  final MapNavigationService mapNavigationService;

  @override
  State<SafeMateShell> createState() => _SafeMateShellState();
}

class _SafeMateShellState extends State<SafeMateShell> {
  List<SafePlace> _places = const [];
  bool _isLoading = true;
  String? _loadError;
  int _selectedTab = 0;
  String? _selectedCategory;
  GeoCoordinates? _currentLocation;
  bool _isLocating = false;
  bool _isSavingPlaces = false;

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
    if (mounted) setState(() => _isSavingPlaces = true);
    try {
      await widget.repository.save(updatedPlaces);
      if (!mounted) return;
      setState(() => _places = updatedPlaces);
    } on PlaceStorageException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save your changes. Try again.')),
      );
    } finally {
      if (mounted) setState(() => _isSavingPlaces = false);
    }
  }

  Future<void> _toggleBookmark(SafePlace place) async {
    final updatedPlaces = _places
        .map(
          (savedPlace) => savedPlace.id == place.id
              ? savedPlace.copyWith(isBookmarked: !savedPlace.isBookmarked)
              : savedPlace,
        )
        .toList();
    await _savePlaces(updatedPlaces);
  }

  Future<void> _enableDistanceSort() async {
    if (!_places.any((place) => place.hasCoordinates)) {
      _showMessage('Add coordinates to a place before sorting by distance.');
      return;
    }

    final continueWithLocation = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Use your location?'),
        content: const Text(
          'SafeMate uses your current device location to sort places with saved coordinates by distance. It stays in memory only and is not saved or shared. Location access is requested only after you continue.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    if (continueWithLocation != true || !mounted) return;

    setState(() {
      _isLocating = true;
      _currentLocation = null;
    });
    try {
      final location = await widget.locationService.getCurrentCoordinates();
      if (!mounted) return;
      setState(() {
        _currentLocation = location;
        _selectedTab = 1;
      });
    } on LocationAccessException catch (error) {
      if (!mounted) return;
      _showMessage(_locationErrorMessage(error.failure));
    } on PlatformException {
      if (!mounted) return;
      _showMessage('SafeMate could not access device location. Please try again.');
    } on MissingPluginException {
      if (!mounted) return;
      _showMessage('Location support is unavailable in this app build.');
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  String _locationErrorMessage(LocationFailure failure) {
    return switch (failure) {
      LocationFailure.permissionDenied =>
        'Location permission was not granted. Distance sorting remains off.',
      LocationFailure.permissionDeniedForever =>
        'Location permission is blocked. Enable it in Android app settings to sort by distance.',
      LocationFailure.servicesDisabled =>
        'Device location is turned off. Enable it and try distance sorting again.',
      LocationFailure.timedOut =>
        'SafeMate could not get a location fix in time. Try again when location is available.',
    };
  }

  void _disableDistanceSort() {
    setState(() => _currentLocation = null);
  }

  Future<void> _navigateToPlace(SafePlace place) async {
    try {
      final launched = await widget.mapNavigationService.open(place);
      if (!mounted || launched) return;
      _showMessage('No map app is available to open this place.');
    } on PlatformException {
      if (!mounted) return;
      _showMessage('Could not open a map app for this place.');
    } on MissingPluginException {
      if (!mounted) return;
      _showMessage('Map navigation is unavailable in this app build.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _openExploreCategory(String? category) {
    setState(() {
      _selectedCategory = category;
      _selectedTab = 1;
    });
  }

  Future<void> _showEmergencyAccess() {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => const EmergencyInformationScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      HomeDashboardScreen(
        places: _places,
        onAddPlace: () => _openForm(),
        onEditPlace: (place) => _openForm(place: place),
        onNavigatePlace: _navigateToPlace,
        onToggleBookmark: _toggleBookmark,
        onExploreCategory: _openExploreCategory,
        onEmergencyAccess: _showEmergencyAccess,
      ),
      ExploreScreen(
        places: _places,
        selectedCategory: _selectedCategory,
        onCategorySelected: (category) => setState(() => _selectedCategory = category),
        onAddPlace: () => _openForm(),
        onEditPlace: (place) => _openForm(place: place),
        onNavigatePlace: _navigateToPlace,
        onToggleBookmark: _toggleBookmark,
        currentLocation: _currentLocation,
        isLocating: _isLocating,
        onEnableDistanceSort: _enableDistanceSort,
        onDisableDistanceSort: _disableDistanceSort,
      ),
      SavedPlacesScreen(
        places: _places,
        onAddPlace: () => _openForm(),
        onEditPlace: (place) => _openForm(place: place),
        onNavigatePlace: _navigateToPlace,
        onToggleBookmark: _toggleBookmark,
        onDeletePlace: _confirmDelete,
      ),
      ProfileScreen(onEmergencyAccess: _showEmergencyAccess),
    ];

    return Scaffold(
      body: Column(
        children: [
          if (_isSavingPlaces) const LinearProgressIndicator(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _loadError != null
                    ? _LoadError(message: _loadError!, onRetry: _loadPlaces)
                    : AbsorbPointer(
                        absorbing: _isSavingPlaces,
                        child: IndexedStack(
                          index: _selectedTab,
                          children: destinations,
                        ),
                      ),
          ),
        ],
      ),
      bottomNavigationBar: _isLoading || _loadError != null
          ? null
          : AbsorbPointer(
              absorbing: _isSavingPlaces,
              child: NavigationBar(
                selectedIndex: _selectedTab,
                onDestinationSelected: (index) =>
                    setState(() => _selectedTab = index),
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
