class AlternativeMedicine {
  final String name;
  final String composition;
  final String manufacturer;
  final String priceRange; // Changed from 'price' to 'priceRange'
  final String reason;

  AlternativeMedicine({
    required this.name,
    required this.composition,
    required this.manufacturer,
    required this.priceRange,
    required this.reason,
  });

  factory AlternativeMedicine.fromJson(Map<String, dynamic> json) {
    return AlternativeMedicine(
      name: json['name'] ?? '',
      composition: json['composition'] ?? '',
      manufacturer: json['manufacturer'] ?? '',
      priceRange: json['price_range'] ?? '', // Updated field name
      reason: json['reason'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'composition': composition,
      'manufacturer': manufacturer,
      'price_range': priceRange, // Updated field name
      'reason': reason,
    };
  }

  // Generate search URL to find this medicine
  String getSearchUrl() {
    final searchQuery = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .replaceAll(RegExp(r'\s+'), '+');

    // Default to 1mg search
    return 'https://www.1mg.com/search/all?name=$searchQuery';
  }
}
