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
  late final TextEditingController _addressController;
  late final TextEditingController _notesController;
  String? _selectedCategory;

  bool get _isEditing => widget.place != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.place?.name);
    _addressController = TextEditingController(text: widget.place?.address);
    _notesController = TextEditingController(text: widget.place?.notes);
    _selectedCategory = widget.place?.category;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final name = _nameController.text.trim();
    final address = _addressController.text.trim();
    final notes = _notesController.text.trim();
    final category = _selectedCategory!;
    final place = widget.place == null
        ? SafePlace(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            name: name,
            address: address,
            notes: notes,
            category: category,
          )
        : widget.place!.copyWith(
            name: name,
            address: address,
            notes: notes,
            category: category,
          );
    Navigator.of(context).pop(place);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit place' : 'Add a place'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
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
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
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
                onChanged: (category) => setState(() => _selectedCategory = category),
                validator: (category) => category == null ? 'Choose a category.' : null,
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
                controller: _notesController,
                textCapitalization: TextCapitalization.sentences,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Add any details you want to remember',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                icon: Icon(_isEditing ? Icons.check_rounded : Icons.add_rounded),
                label: Text(_isEditing ? 'Save changes' : 'Save place'),
              ),
            ],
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
}
