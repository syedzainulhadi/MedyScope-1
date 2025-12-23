import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../services/groq_api.dart';        // ✅ FIXED
import '../../data/models/alternative_medicine.dart';
import '../widgets/alternative_medicine_card.dart';

class AlternativesResultPage extends StatefulWidget {
  final String medicineName;

  const AlternativesResultPage({Key? key, required this.medicineName})
      : super(key: key);

  @override
  State<AlternativesResultPage> createState() => _AlternativesResultPageState();
}

class _AlternativesResultPageState extends State<AlternativesResultPage> {
  List<AlternativeMedicine> alternatives = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchAlternatives();
  }

  Future<void> _fetchAlternatives() async {
  setState(() {
    isLoading = true;
    errorMessage = null;
  });

  try {
    print('🔍 Searching alternatives for: ${widget.medicineName}');
    
    final response = await GroqAPI.searchMedicineAlternatives(widget.medicineName);
    
    print('📥 Raw API Response: $response');

    // Clean the response
    String cleanedResponse = response.trim();
    
    // Remove markdown code blocks
    if (cleanedResponse.startsWith('```json')) {
      cleanedResponse = cleanedResponse
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();
    } else if (cleanedResponse.startsWith('```')) {
      cleanedResponse = cleanedResponse.replaceAll('```', '').trim();
    }
    
    // Remove any leading/trailing text before/after JSON
    final jsonStart = cleanedResponse.indexOf('[');
    final jsonEnd = cleanedResponse.lastIndexOf(']');
    
    if (jsonStart != -1 && jsonEnd != -1) {
      cleanedResponse = cleanedResponse.substring(jsonStart, jsonEnd + 1);
    }

    print('🧹 Cleaned Response: $cleanedResponse');

    // Parse JSON
    final List<dynamic> jsonData = jsonDecode(cleanedResponse);
    final List<AlternativeMedicine> fetchedAlternatives =
        jsonData.map((item) => AlternativeMedicine.fromJson(item)).toList();

    print('✅ Found ${fetchedAlternatives.length} alternatives');

    setState(() {
      alternatives = fetchedAlternatives;
      isLoading = false;
    });
  } catch (e, stackTrace) {
    print('❌ Error: $e');
    print('📍 Stack trace: $stackTrace');
    
    setState(() {
      errorMessage = 'Failed to fetch alternatives.\n\nError: ${e.toString()}\n\nPlease check your Gemini API key and try again.';
      isLoading = false;
    });
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Alternatives for ${widget.medicineName}'),
        backgroundColor: Colors.purple,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.purple),
                  SizedBox(height: 20),
                  Text(
                    'Finding alternatives...',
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
                          onPressed: _fetchAlternatives,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple,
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
              : alternatives.isEmpty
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
                              'No alternatives found for "${widget.medicineName}"',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Try searching with a different medicine name',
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
                                backgroundColor: Colors.purple,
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
                      onRefresh: _fetchAlternatives,
                      color: Colors.purple,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: alternatives.length + 1,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${alternatives.length} Alternatives Found',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.purple,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  const Text(
                                    'Tap "Search Online" to find where to buy',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                          return AlternativeMedicineCard(
                            alternative: alternatives[index - 1],
                          );
                        },
                      ),
                    ),
    );
  }
}
