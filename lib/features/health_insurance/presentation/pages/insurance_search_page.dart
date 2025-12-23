import 'package:flutter/material.dart';
import 'insurance_results_page.dart';

class InsuranceSearchPage extends StatefulWidget {
  const InsuranceSearchPage({Key? key}) : super(key: key);

  @override
  State<InsuranceSearchPage> createState() => _InsuranceSearchPageState();
}

class _InsuranceSearchPageState extends State<InsuranceSearchPage> {
  final TextEditingController _ageController = TextEditingController();
  String _selectedCover = '5 Lakh';
  final List<String> _coverOptions = [
    '3 Lakh',
    '5 Lakh',
    '10 Lakh',
    '15 Lakh',
    '20 Lakh',
    '25 Lakh',
    '50 Lakh',
  ];

  void _searchInsurance() {
    final age = _ageController.text.trim();
    if (age.isNotEmpty && int.tryParse(age) != null) {
      final ageInt = int.parse(age);
      if (ageInt >= 18 && ageInt <= 100) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => InsuranceResultsPage(
              age: ageInt,
              coverAmount: _selectedCover,
            ),
          ),
        );
      } else {
        _showError('Please enter age between 18 and 100');
      }
    } else {
      _showError('Please enter a valid age');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Health Insurance'),
        backgroundColor: Colors.indigo,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                '🏥 Health Insurance',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Compare plans across top insurance providers',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 40),

              // Age Input
              const Text(
                'Your Age',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Enter your age (e.g., 30)',
                  prefixIcon: const Icon(Icons.person, color: Colors.indigo),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.indigo),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.indigo, width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
              ),
              const SizedBox(height: 30),

              // Cover Amount Selection
              const Text(
                'Coverage Amount',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.indigo),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCover,
                    isExpanded: true,
                    icon: const Icon(Icons.arrow_drop_down, color: Colors.indigo),
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                    items: _coverOptions.map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text('₹$value'),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedCover = newValue!;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Search Button
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _searchInsurance,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 3,
                  ),
                  child: const Text(
                    'Compare Plans',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Info Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.indigo[50],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.indigo.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '📋 We compare across:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo[700],
                      ),
                    ),
                    const SizedBox(height: 15),
                    const _PlatformChip(name: 'PolicyBazaar'),
                    const _PlatformChip(name: 'Acko'),
                    const _PlatformChip(name: 'Care Health'),
                    const _PlatformChip(name: 'Star Health'),
                    const _PlatformChip(name: 'HDFC Ergo'),
                    const _PlatformChip(name: 'ICICI Lombard'),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _ageController.dispose();
    super.dispose();
  }
}

class _PlatformChip extends StatelessWidget {
  final String name;

  const _PlatformChip({required this.name});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.indigo, size: 20),
          const SizedBox(width: 10),
          Text(
            name,
            style: const TextStyle(fontSize: 16, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}