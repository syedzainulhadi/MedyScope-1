import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/insurance_plan.dart';

class InsuranceCard extends StatelessWidget {
  final InsurancePlan plan;

  const InsuranceCard({Key? key, required this.plan}) : super(key: key);

  Future<void> _launchURL(BuildContext context) async {
    final url = plan.getPlatformUrl();
    final Uri uri = Uri.parse(url);

    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        throw Exception('Could not launch $url');
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open website. Please try again.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Color _getPlatformColor(String platform) {
    switch (platform.toLowerCase()) {
      case 'policybazaar':
        return Colors.red;
      case 'acko':
        return Colors.orange;
      case 'care health':
      case 'care':
        return Colors.blue;
      case 'star health':
      case 'star':
        return Colors.purple;
      case 'hdfc ergo':
      case 'hdfc':
        return Colors.indigo;
      case 'icici lombard':
      case 'icici':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  IconData _getPlatformIcon(String platform) {
    switch (platform.toLowerCase()) {
      case 'policybazaar':
        return Icons.storefront;
      case 'acko':
        return Icons.speed;
      case 'care health':
      case 'care':
        return Icons.favorite;
      case 'star health':
      case 'star':
        return Icons.star;
      case 'hdfc ergo':
      case 'hdfc':
        return Icons.account_balance;
      case 'icici lombard':
      case 'icici':
        return Icons.business;
      default:
        return Icons.shield;
    }
  }

  @override
  Widget build(BuildContext context) {
    final platformColor = _getPlatformColor(plan.platform);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient(
            colors: [Colors.white, platformColor.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Platform Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: platformColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getPlatformIcon(plan.platform),
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      plan.platform.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Plan Name
              Text(
                plan.planName,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),

              // Cover Amount
              Row(
                children: [
                  Icon(Icons.shield_outlined, size: 18, color: Colors.grey[600]),
                  const SizedBox(width: 6),
                  Text(
                    'Cover: ${plan.coverAmount}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Features
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_circle, size: 18, color: platformColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        plan.features,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black87,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Premium & Get Quote Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Premium
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Annual Premium',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        plan.annualPremium,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: platformColor,
                        ),
                      ),
                    ],
                  ),

                  // Get Quote Button
                  ElevatedButton.icon(
                    onPressed: () => _launchURL(context),
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: const Text('Get Quote'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: platformColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 2,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}