class InsurancePlan {
  final String platform;
  final String planName;
  final String coverAmount;
  final String annualPremium;
  final String features;

  InsurancePlan({
    required this.platform,
    required this.planName,
    required this.coverAmount,
    required this.annualPremium,
    required this.features,
  });

  factory InsurancePlan.fromJson(Map<String, dynamic> json) {
    return InsurancePlan(
      platform: json['platform'] ?? '',
      planName: json['plan_name'] ?? '',
      coverAmount: json['cover_amount'] ?? '',
      annualPremium: json['annual_premium'] ?? '',
      features: json['features'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'platform': platform,
      'plan_name': planName,
      'cover_amount': coverAmount,
      'annual_premium': annualPremium,
      'features': features,
    };
  }

  // Generate URL to platform's health insurance page
  String getPlatformUrl() {
    switch (platform.toLowerCase()) {
      case 'policybazaar':
        return 'https://www.policybazaar.com/health-insurance/';
      case 'acko':
        return 'https://www.acko.com/health-insurance/';
      case 'care health':
      case 'care':
        return 'https://www.careinsurance.com/health-insurance-plans.html';
      case 'star health':
      case 'star':
        return 'https://www.starhealth.in/health-insurance';
      case 'hdfc ergo':
      case 'hdfc':
        return 'https://www.hdfcergo.com/health-insurance';
      case 'icici lombard':
      case 'icici':
        return 'https://www.icicilombard.com/health-insurance';
      default:
        return 'https://www.google.com/search?q=health+insurance+india';
    }
  }
}