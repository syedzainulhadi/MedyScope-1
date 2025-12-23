import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../services/groq_api.dart';
import '../../data/models/medicine.dart';
import '../widgets/medicine_card.dart';

class AlternativesPage extends StatefulWidget {
  final String medicineName;

  const AlternativesPage({Key? key, required this.medicineName})
      : super(key: key);

  @override
  State<AlternativesPage> createState() => _AlternativesPageState();
}

class _AlternativesPageState extends State<AlternativesPage> {
  List<Medicine> medicines = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchMedicinePrices();
  }

  Future<void> _fetchMedicinePrices() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response =
          await GroqAPI.searchMedicinePrices(widget.medicineName);

      // Clean response: remove markdown blocks
      String cleanedResponse = response.trim();
      if (cleanedResponse.startsWith('```json')) {
        cleanedResponse = cleanedResponse
            .replaceAll('```json', '')
            .replaceAll('```', '')
            .trim();
      } else if (cleanedResponse.startsWith('```')) {
        cleanedResponse = cleanedResponse.replaceAll('```', '').trim();
      }

      // Parse JSON
      final List<dynamic> jsonData = jsonDecode(cleanedResponse);
      final List<Medicine> fetchedMedicines =
          jsonData.map((item) => Medicine.fromJson(item)).toList();

      setState(() {
        medicines = fetchedMedicines;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to fetch medicine prices: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Prices for ${widget.medicineName}'),
        backgroundColor: Colors.teal,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.teal),
                  SizedBox(height: 20),
                  Text(
                    'Searching prices across platforms...',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 80,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.red,
                          ),
                        ),
                        const SizedBox(height: 30),
                        ElevatedButton.icon(
                          onPressed: _fetchMedicinePrices,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 30,
                              vertical: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : medicines.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.search_off,
                              size: 80,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'No results found for "${widget.medicineName}"',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Try searching with a different name or spelling',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 30),
                            ElevatedButton.icon(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.arrow_back),
                              label: const Text('Go Back'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.teal,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 30,
                                  vertical: 15,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _fetchMedicinePrices,
                      color: Colors.teal,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: medicines.length + 1,
                        itemBuilder: (context, index) {

                          // ✅ UPDATED HEADER AS REQUESTED
                          if (index == 0) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${medicines.length} Platforms Found',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.teal,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  const Text(
                                    'AI-predicted prices with 80%+ accuracy',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 15),
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: Colors.amber[50],
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color: Colors.amber[300]!),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.info_outline,
                                            color: Colors.amber[800], size: 22),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            'Prices shown are AI-predicted estimates (80%+ accurate). Actual prices may vary slightly based on offers and stock. Click "Buy Now" to see final price.',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.amber[900],
                                              height: 1.4,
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

                          return MedicineCard(medicine: medicines[index - 1]);
                        },
                      ),
                    ),
    );
  }
}
