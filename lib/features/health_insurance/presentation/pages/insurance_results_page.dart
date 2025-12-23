import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../services/groq_api.dart';
import '../../data/models/insurance_plan.dart';
import '../widgets/insurance_card.dart';

class InsuranceResultsPage extends StatefulWidget {
  final int age;
  final String coverAmount;

  const InsuranceResultsPage({
    Key? key,
    required this.age,
    required this.coverAmount,
  }) : super(key: key);

  @override
  State<InsuranceResultsPage> createState() => _InsuranceResultsPageState();
}

class _InsuranceResultsPageState extends State<InsuranceResultsPage> {
  List<InsurancePlan> plans = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchInsurancePlans();
  }

  Future<void> _fetchInsurancePlans() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      print('🔍 Fetching insurance plans for age: ${widget.age}, cover: ${widget.coverAmount}');

      final response = await GroqAPI.searchInsurancePlans(
        age: widget.age,
        coverAmount: widget.coverAmount,
      );

      print('📥 Raw API Response: $response');

      // Clean the response
      String cleanedResponse = response.trim();
      if (cleanedResponse.startsWith('```json')) {
        cleanedResponse = cleanedResponse
            .replaceAll('```json', '')
            .replaceAll('```', '')
            .trim();
      } else if (cleanedResponse.startsWith('```')) {
        cleanedResponse = cleanedResponse.replaceAll('```', '').trim();
      }

      // Extract JSON array
      final jsonStart = cleanedResponse.indexOf('[');
      final jsonEnd = cleanedResponse.lastIndexOf(']');
      if (jsonStart != -1 && jsonEnd != -1) {
        cleanedResponse = cleanedResponse.substring(jsonStart, jsonEnd + 1);
      }

      print('🧹 Cleaned Response: $cleanedResponse');

      // Parse JSON
      final List<dynamic> jsonData = jsonDecode(cleanedResponse);
      final List<InsurancePlan> fetchedPlans =
          jsonData.map((item) => InsurancePlan.fromJson(item)).toList();

      print('✅ Found ${fetchedPlans.length} plans');

      setState(() {
        plans = fetchedPlans;
        isLoading = false;
      });
    } catch (e, stackTrace) {
      print('❌ Error: $e');
      print('📍 Stack trace: $stackTrace');

      setState(() {
        errorMessage = 'Failed to fetch insurance plans: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Plans for ${widget.age}Y, ₹${widget.coverAmount}'),
        backgroundColor: Colors.indigo,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.indigo),
                  SizedBox(height: 20),
                  Text(
                    'Comparing insurance plans...',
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
                          onPressed: _fetchInsurancePlans,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo,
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
              : plans.isEmpty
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
                            const Text(
                              'No plans found',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 30),
                            ElevatedButton.icon(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.arrow_back),
                              label: const Text('Go Back'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.indigo,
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
                      onRefresh: _fetchInsurancePlans,
                      color: Colors.indigo,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: plans.length + 1,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${plans.length} Plans Found',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.indigo,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  const Text(
                                    'AI-estimated premiums (80%+ accurate)',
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
                                      border: Border.all(color: Colors.amber[300]!),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.info_outline,
                                            color: Colors.amber[800], size: 22),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            'Premiums are AI-estimated. Final price depends on medical history, lifestyle, and other factors. Visit websites for accurate quotes.',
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
                          return InsuranceCard(plan: plans[index - 1]);
                        },
                      ),
                    ),
    );
  }
}