class SafePlace {
  static const categories = [
    'Medical',
    'Police',
    'Police booths',
    'Fire & rescue',
    'Pharmacy',
    'Help desks',
    'Shelter',
    'Transport',
    'Well-lit public places',
    'Other',
  ];

  const SafePlace({
    required this.id,
    required this.name,
    required this.address,
    required this.notes,
    required this.category,
  });

  final String id;
  final String name;
  final String address;
  final String notes;
  final String category;

  SafePlace copyWith({
    String? name,
    String? address,
    String? notes,
    String? category,
  }) {
    return SafePlace(
      id: id,
      name: name ?? this.name,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      category: category ?? this.category,
    );
  }

  Map<String, Object> toJson() => {
        'id': id,
        'name': name,
        'address': address,
        'notes': notes,
        'category': category,
      };

  factory SafePlace.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('A saved place has an invalid format.');
    }

    final id = value['id'];
    final name = value['name'];
    final address = value['address'];
    final notes = value['notes'];
    if (id is! String || name is! String || address is! String || notes is! String) {
      throw const FormatException('A saved place is missing required fields.');
    }
    final storedCategory = value['category'];
    final category = storedCategory is String && categories.contains(storedCategory)
        ? storedCategory
        : 'Other';

    return SafePlace(
      id: id,
      name: name,
      address: address,
      notes: notes,
      category: category,
    );
  }
}
