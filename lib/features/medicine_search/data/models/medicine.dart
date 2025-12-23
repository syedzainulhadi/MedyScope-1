class Medicine {
  final String platform;
  final String medicineName;
  final String quantity;
  final String price; // Changed from priceRange to price

  Medicine({
    required this.platform,
    required this.medicineName,
    required this.quantity,
    required this.price,
  });

  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      platform: json['platform'] ?? '',
      medicineName: json['medicine_name'] ?? '',
      quantity: json['quantity'] ?? '',
      price: json['price'] ?? 'Check Website',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'platform': platform,
      'medicine_name': medicineName,
      'quantity': quantity,
      'price': price,
    };
  }

  // Generate search URL for each platform with proper encoding
  String getSearchUrl() {
    String searchTerm = medicineName
        .replaceAll(RegExp(r'\d+\s*mg', caseSensitive: false), '')
        .replaceAll(RegExp(r'\d+\s*ml', caseSensitive: false), '')
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .trim();
    
    final encodedQuery = Uri.encodeComponent(searchTerm);

    switch (platform.toLowerCase()) {
      case '1mg':
        return 'https://www.1mg.com/search/all?name=$encodedQuery';
      case 'pharmeasy':
        return 'https://pharmeasy.in/search/all?name=$encodedQuery';
      case 'netmeds':
        return 'https://www.netmeds.com/catalogsearch/result?q=$encodedQuery';
      case 'truemeds':
        return 'https://www.truemeds.in/search?searchterm=$encodedQuery';
      case 'apollo pharmacy':
      case 'apollo':
        return 'https://www.apollopharmacy.in/search-medicines/$encodedQuery';
      case 'wellness forever':
      case 'wellness':
        return 'https://www.wellnessforever.com/search?q=$encodedQuery';
      default:
        return 'https://www.google.com/search?q=$encodedQuery+buy+online+india';
    }
  }
}