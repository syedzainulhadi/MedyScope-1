import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/medicine.dart';

class MedicineCard extends StatelessWidget {
  final Medicine medicine;

  const MedicineCard({Key? key, required this.medicine}) : super(key: key);

  Future<void> _launchURL(BuildContext context) async {
    final searchUrl = medicine.getSearchUrl();
    final Uri url = Uri.parse(searchUrl);

    try {
      final launched = await launchUrl(url, mode: LaunchMode.externalApplication);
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
      case '1mg':
        return Colors.orange;
      case 'pharmeasy':
        return Colors.teal;
      case 'netmeds':
        return Colors.blue;
      case 'truemeds':
        return Colors.green;
      case 'apollo pharmacy':
      case 'apollo':
        return Colors.red;
      case 'wellness forever':
      case 'wellness':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getPlatformIcon(String platform) {
    switch (platform.toLowerCase()) {
      case '1mg':
        return Icons.local_hospital;
      case 'pharmeasy':
        return Icons.medical_services;
      case 'netmeds':
        return Icons.medication;
      case 'truemeds':
        return Icons.vaccines;
      case 'apollo pharmacy':
      case 'apollo':
        return Icons.local_pharmacy;
      case 'wellness forever':
      case 'wellness':
        return Icons.health_and_safety;
      default:
        return Icons.store;
    }
  }

  @override
  Widget build(BuildContext context) {
    final platformColor = _getPlatformColor(medicine.platform);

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
                      _getPlatformIcon(medicine.platform),
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      medicine.platform.toUpperCase(),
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

              // Medicine Name
              Text(
                medicine.medicineName,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),

              // Quantity
              Row(
                children: [
                  Icon(Icons.inventory_2_outlined,
                      size: 18, color: Colors.grey[600]),
                  const SizedBox(width: 6),
                  Text(
                    medicine.quantity,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Price & Buy Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Price
                  Text(
                    medicine.price,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: platformColor,
                    ),
                  ),

                  // Buy Now Button
                  ElevatedButton.icon(
                    onPressed: () => _launchURL(context),
                    icon: const Icon(Icons.shopping_cart, size: 18),
                    label: const Text('Buy Now'),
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