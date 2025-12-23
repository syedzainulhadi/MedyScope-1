// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:medyscope/core/constants/api_config.dart';

// class MedicineApi {
//   // Search medicines using RxNorm API
//   static Future<List<Map<String, dynamic>>> searchMedicines(String query) async {
//     try {
//       final response = await http.get(
//         Uri.parse('${ApiConfig.rxNormBaseUrl}${ApiConfig.rxNormSearch}?name=$query'),
//       );

//       if (response.statusCode == 200) {
//         return _parseResponse(response.body, query);
//       }
//       return [];
//     } catch (e) {
//       print('Medicine API error: $e');
//       return [];
//     }
//   }

//   static List<Map<String, dynamic>> _parseResponse(String body, String query) {
//     final data = json.decode(body);
//     final medicines = <Map<String, dynamic>>[];
//     final drugGroup = data['drugGroup'];

//     if (drugGroup != null) {
//       final conceptGroups = drugGroup['conceptGroup'] as List?;
//       if (conceptGroups != null) {
//         for (var group in conceptGroups) {
//           final concepts = group['conceptProperties'] as List?;
//           if (concepts != null) {
//             for (var concept in concepts) {
//               medicines.add({
//                 'id': concept['rxcui']?.toString() ?? '',
//                 'name': concept['name'] ?? query,
//                 'genericName': concept['synonym'] ?? '',
//                 'strength': _extractStrength(concept['name'] ?? ''),
//                 'form': '',
//               });
//             }
//           }
//         }
//       }
//     }
//     return medicines;
//   }

//   static String _extractStrength(String text) {
//     final pattern = RegExp(r'(\d+\s*(mg|g|mcg|ml))', caseSensitive: false);
//     final match = pattern.firstMatch(text);
//     return match?.group(0) ?? '';
//   }
// }