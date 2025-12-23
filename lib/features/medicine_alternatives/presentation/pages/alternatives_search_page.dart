import 'package:flutter/material.dart';
import 'alternatives_result_page.dart';

class AlternativesSearchPage extends StatefulWidget {
  const AlternativesSearchPage({Key? key}) : super(key: key);

  @override
  State<AlternativesSearchPage> createState() => _AlternativesSearchPageState();
}

class _AlternativesSearchPageState extends State<AlternativesSearchPage> {
  final TextEditingController _searchController = TextEditingController();

  void _searchAlternatives() {
    final medicineName = _searchController.text.trim();
    if (medicineName.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              AlternativesResultPage(medicineName: medicineName),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a medicine name'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Find Medicine Alternatives'),
        backgroundColor: Colors.purple,
        elevation: 0,
      ),

      // ⭐⭐ UPDATED SECTION — REPLACED EXACTLY AS YOU SAID ⭐⭐
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                '💊 Medicine Alternatives',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Find cheaper alternatives with similar composition',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 40),
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Enter medicine name (e.g., Crocin)',
                  prefixIcon:
                      const Icon(Icons.medical_services, color: Colors.purple),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.purple),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide:
                        const BorderSide(color: Colors.purple, width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
                onSubmitted: (_) => _searchAlternatives(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _searchAlternatives,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 3,
                  ),
                  child: const Text(
                    'Find Alternatives',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              _buildInfoCard(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      // ⭐⭐ END OF UPDATED SECTION ⭐⭐
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.purple[50],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.purple.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📋 What are alternatives?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.purple[700],
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'Alternative medicines contain the same active ingredient but may be:',
            style: TextStyle(fontSize: 15, color: Colors.black87),
          ),
          const SizedBox(height: 10),
          _buildInfoPoint('✓ Manufactured by different companies'),
          _buildInfoPoint('✓ Available at lower prices'),
          _buildInfoPoint('✓ Same effectiveness and composition'),
          _buildInfoPoint('✓ Approved by regulatory authorities'),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber[50],
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.amber[200]!),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.amber[800], size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Always consult your doctor before switching medicines',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.amber[900],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.purple[400], size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
