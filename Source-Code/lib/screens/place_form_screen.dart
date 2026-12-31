import 'package:material_ui/material_ui.dart';

import '../models/safe_place.dart';
import '../theme/app_theme.dart';

class PlaceFormScreen extends StatefulWidget {
  const PlaceFormScreen({super.key, this.place});

  final SafePlace? place;

  @override
  State<PlaceFormScreen> createState() => _PlaceFormScreenState();
}

class _PlaceFormScreenState extends State<PlaceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _areaController;
  late final TextEditingController _addressController;
  late final TextEditingController _openingHoursController;
  late final TextEditingController _notesController;
  late final TextEditingController _latitudeController;
  late final TextEditingController _longitudeController;
  String? _selectedCategory;

  bool get _isEditing => widget.place != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.place?.name);
    _areaController = TextEditingController(text: widget.place?.area);
    _addressController = TextEditingController(text: widget.place?.address);
    _openingHoursController = TextEditingController(
      text: widget.place?.openingHours,
    );
    _notesController = TextEditingController(text: widget.place?.notes);
    _latitudeController = TextEditingController(
      text: widget.place?.latitude?.toString(),
    );
    _longitudeController = TextEditingController(
      text: widget.place?.longitude?.toString(),
    );
    _selectedCategory = widget.place?.category;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _areaController.dispose();
    _addressController.dispose();
    _openingHoursController.dispose();
    _notesController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final name = _nameController.text.trim();
    final area = _areaController.text.trim();
    final address = _addressController.text.trim();
    final openingHours = _openingHoursController.text.trim();
    final notes = _notesController.text.trim();
    final category = _selectedCategory!;
    final latitudeText = _latitudeController.text.trim();
    final longitudeText = _longitudeController.text.trim();
    final place = SafePlace(
      id: widget.place?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      area: area,
      address: address,
      notes: notes,
      category: category,
      openingHours: openingHours,
      latitude: latitudeText.isEmpty ? null : double.parse(latitudeText),
      longitude: longitudeText.isEmpty ? null : double.parse(longitudeText),
      isBookmarked: widget.place?.isBookmarked ?? false,
    );
    Navigator.of(context).pop(place);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit place' : 'Add a place')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppTheme.softPink,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.shield_outlined,
                        color: AppTheme.navy,
                        size: 28,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'Add the details you want to keep close.',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: AppTheme.navy,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'PLACE DETAILS',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: const Key('place-category'),
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: SafePlace.categories
                      .map(
                        (category) => DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        ),
                      )
                      .toList(),
                  onChanged: (category) =>
                      setState(() => _selectedCategory = category),
                  validator: (category) =>
                      category == null ? 'Choose a category.' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('place-name'),
                  controller: _nameController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Place name',
                    hintText: 'Enter a name',
                    border: OutlineInputBorder(),
                  ),
                  validator: _requiredField,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('place-area'),
                  controller: _areaController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Area or locality (optional)',
                    hintText: 'Enter a neighborhood, town, or district',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('place-address'),
                  controller: _addressController,
                  textCapitalization: TextCapitalization.sentences,
                  keyboardType: TextInputType.streetAddress,
                  minLines: 2,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Address',
                    hintText: 'Enter the full address',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  validator: _requiredField,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('place-opening-hours'),
                  controller: _openingHoursController,
                  decoration: const InputDecoration(
                    labelText: 'Opening hours (optional)',
                    hintText: 'Enter the usual opening hours',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'COORDINATES (OPTIONAL)',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Enter both coordinates to sort by distance and open the exact map location.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const Key('place-latitude'),
                        controller: _latitudeController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Latitude',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            _validateCoordinate(value, isLatitude: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        key: const Key('place-longitude'),
                        controller: _longitudeController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Longitude',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            _validateCoordinate(value, isLatitude: false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('place-notes'),
                  controller: _notesController,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Personal notes (optional)',
                    hintText: 'Add details you want to remember',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDE9F8),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.lock_outline, color: AppTheme.navy, size: 19),
                      SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          'Your place details are stored locally.',
                          style: TextStyle(color: AppTheme.navy, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: _save,
                  icon: Icon(
                    _isEditing ? Icons.check_rounded : Icons.add_rounded,
                  ),
                  label: Text(_isEditing ? 'Save changes' : 'Save place'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _requiredField(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter this detail.';
    }
    return null;
  }

  String? _validateCoordinate(String? value, {required bool isLatitude}) {
    final coordinate = value?.trim() ?? '';
    final otherCoordinate = isLatitude
        ? _longitudeController.text.trim()
        : _latitudeController.text.trim();
    if (coordinate.isEmpty && otherCoordinate.isEmpty) return null;
    if (coordinate.isEmpty || otherCoordinate.isEmpty) {
      return 'Enter both coordinates.';
    }

    final parsedCoordinate = double.tryParse(coordinate);
    final minimum = isLatitude ? -90.0 : -180.0;
    final maximum = isLatitude ? 90.0 : 180.0;
    if (parsedCoordinate == null ||
        !parsedCoordinate.isFinite ||
        parsedCoordinate < minimum ||
        parsedCoordinate > maximum) {
      return isLatitude
          ? 'Enter a latitude from -90 to 90.'
          : 'Enter a longitude from -180 to 180.';
    }
    return null;
  }
}
