// import 'dart:convert';
// import 'package:http/http.dart' as http;
// // import 'package:flutter_dotenv/flutter_dotenv.dart';
// import 'package:medyscope/core/constants/api_config.dart';
// import '../data/models/medicine.dart';

// class MedicineService {
//   // Search medicine by name using RxNorm API
//   Future<List<Medicine>> searchMedicine(String query) async {
//     try {
//       final response = await http.get(
//         Uri.parse('${ApiConfig.rxNormBaseUrl}${ApiConfig.rxNormSearch}?name=$query'),
//       );

//       if (response.statusCode == 200) {
//         return _parseRxNormResponse(response.body, query);
//       }
//       return [];
//     } catch (e) {
//       print('Search error: $e');
//       return _getMockMedicines(query);
//     }
//   }

//   List<Medicine> _parseRxNormResponse(String responseBody, String query) {
//     final data = json.decode(responseBody);
//     final medicines = <Medicine>[];
//     final drugGroup = data['drugGroup'];

//     if (drugGroup != null) {
//       final conceptGroups = drugGroup['conceptGroup'] as List?;
//       if (conceptGroups != null) {
//         for (var group in conceptGroups) {
//           final concepts = group['conceptProperties'] as List?;
//           if (concepts != null) {
//             for (var concept in concepts) {
//               medicines.add(Medicine(
//                 id: concept['rxcui']?.toString() ?? '',
//                 name: concept['name'] ?? query,
//                 genericName: concept['synonym'] ?? '',
//                 strength: _extractStrength(concept['name'] ?? ''),
//                 form: '',
//                 composition: [],
//               ));
//             }
//           }
//         }
//       }
//     }
//     return medicines;
//   }

//   String _extractStrength(String name) {
//     final pattern = RegExp(r'(\d+\s*(mg|g|mcg|ml))', caseSensitive: false);
//     final match = pattern.firstMatch(name);
//     return match?.group(0) ?? '';
//   }

//   // Get alternatives (medicines with same composition)
//   Future<List<Alternative>> getAlternatives(String medicineName) async {
//     // In real app, you would search for medicines with same ingredients
//     // For demo, return mock alternatives
//     return [
//       Alternative(
//         id: '1',
//         name: 'Paracetamol 650mg',
//         genericName: 'Paracetamol',
//         strength: '650mg',
//         form: 'Tablet',
//         similarity: 95,
//       ),
//       Alternative(
//         id: '2',
//         name: 'Crocin Advance',
//         genericName: 'Paracetamol',
//         strength: '500mg',
//         form: 'Tablet',
//         similarity: 90,
//       ),
//     ];
//   }

//   List<Medicine> _getMockMedicines(String query) {
//     return [
//       Medicine(
//         id: '1',
//         name: query,
//         genericName: 'Paracetamol',
//         strength: '650mg',
//         form: 'Tablet',
//         composition: ['Paracetamol'],
//       ),
//     ];
//   }
// }