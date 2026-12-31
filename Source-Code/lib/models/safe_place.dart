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
    this.area = '',
    this.openingHours = '',
    this.latitude,
    this.longitude,
    this.isBookmarked = false,
  });

  final String id;
  final String name;
  final String address;
  final String notes;
  final String category;
  final String area;
  final String openingHours;
  final double? latitude;
  final double? longitude;
  final bool isBookmarked;

  bool get hasCoordinates => latitude != null && longitude != null;

  SafePlace copyWith({
    String? name,
    String? address,
    String? notes,
    String? category,
    String? area,
    String? openingHours,
    double? latitude,
    double? longitude,
    bool? isBookmarked,
    bool clearCoordinates = false,
  }) {
    return SafePlace(
      id: id,
      name: name ?? this.name,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      category: category ?? this.category,
      area: area ?? this.area,
      openingHours: openingHours ?? this.openingHours,
      latitude: clearCoordinates ? null : latitude ?? this.latitude,
      longitude: clearCoordinates ? null : longitude ?? this.longitude,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'address': address,
        'notes': notes,
        'category': category,
        'area': area,
        'openingHours': openingHours,
        'latitude': latitude,
        'longitude': longitude,
        'isBookmarked': isBookmarked,
      };

  factory SafePlace.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('A saved place has an invalid format.');
    }

    final id = value['id'];
    final name = value['name'];
    final address = value['address'];
    final notes = value['notes'];
    final storedArea = value['area'];
    final storedOpeningHours = value['openingHours'];
    final storedLatitude = value['latitude'];
    final storedLongitude = value['longitude'];
    final storedIsBookmarked = value['isBookmarked'];
    if (id is! String ||
        name is! String ||
        address is! String ||
        notes is! String) {
      throw const FormatException('A saved place is missing required fields.');
    }
    if (storedArea != null && storedArea is! String) {
      throw const FormatException('A saved place has an invalid area.');
    }
    if (storedOpeningHours != null && storedOpeningHours is! String) {
      throw const FormatException('A saved place has invalid opening hours.');
    }
    if (storedIsBookmarked != null && storedIsBookmarked is! bool) {
      throw const FormatException('A saved place has an invalid bookmark value.');
    }

    double? latitude;
    double? longitude;
    if (storedLatitude != null || storedLongitude != null) {
      if (storedLatitude is! num || storedLongitude is! num) {
        throw const FormatException('A saved place has incomplete coordinates.');
      }
      final parsedLatitude = storedLatitude.toDouble();
      final parsedLongitude = storedLongitude.toDouble();
      if (!parsedLatitude.isFinite ||
          parsedLatitude < -90 ||
          parsedLatitude > 90 ||
          !parsedLongitude.isFinite ||
          parsedLongitude < -180 ||
          parsedLongitude > 180) {
        throw const FormatException('A saved place has invalid coordinates.');
      }
      latitude = parsedLatitude;
      longitude = parsedLongitude;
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
      area: storedArea is String ? storedArea : '',
      openingHours: storedOpeningHours is String ? storedOpeningHours : '',
      latitude: latitude,
      longitude: longitude,
      isBookmarked: storedIsBookmarked is bool ? storedIsBookmarked : false,
    );
  }

  bool matchesSearch(String query) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return true;

    return name.toLowerCase().contains(normalizedQuery) ||
        area.toLowerCase().contains(normalizedQuery) ||
        address.toLowerCase().contains(normalizedQuery) ||
        openingHours.toLowerCase().contains(normalizedQuery) ||
        notes.toLowerCase().contains(normalizedQuery) ||
        category.toLowerCase().contains(normalizedQuery);
  }
}
