// // import 'dart:io';
// import 'package:flutter_tesseract_ocr/flutter_tesseract_ocr.dart';

// class OCRApi {
//   // ⚠️ FREE: Uses Tesseract OCR (offline, no API key)
//   static Future<String> scanImage(String imagePath) async {
//     try {
//       print('🔍 Starting OCR scan for: $imagePath');
      
//       // 100% FREE OFFLINE OCR
//       final text = await FlutterTesseractOcr.extractText(
//         imagePath,
//         language: 'eng',  // English language
//         args: {
//           "preserve_interword_spaces": "1",
//           "psm": "3",  // Page segmentation mode
//           "oem": "3",  // OCR Engine mode
//         },
//       );
      
//       print('✅ OCR completed. Text length: ${text.length}');
//       return text;
      
//     } catch (e) {
//       print('❌ OCR error: $e');
//       return '''Unable to scan the image. This could be due to:

// 1. **Poor image quality** - Ensure good lighting
// 2. **Blurry text** - Hold camera steady
// 3. **Language not supported** - Currently supports English only
// 4. **Text too small** - Zoom in on the prescription

// **You can:**
// • Take a clearer photo
// • Type the prescription manually
// • Ensure English text only''';
//     }
//   }

//   // Extract medicine names from scanned text
//   static List<String> extractMedicines(String text) {
//     final medicines = <String>{};
//     final lines = text.split('\n');
    
//     // Common medicine patterns (case insensitive)
//     final medicinePatterns = [
//       r'paracetamol', r'ibuprofen', r'amoxicillin', r'azithromycin',
//       r'cetirizine', r'levocetirizine', r'omeprazole', r'ranitidine',
//       r'metformin', r'atorvastatin', r'aspirin', r'diclofenac',
//       r'vitamin', r'calcium', r'iron', r'zinc',
//       r'dolo', r'crocin', r'digene', r'gelusil',
//     ];
    
//     // Strength patterns (e.g., 500mg, 250mg, 10ml)
//     final strengthPattern = RegExp(r'\b\d+\s*(mg|mcg|ml|g|IU)\b', caseSensitive: false);
    
//     for (var line in lines) {
//       final trimmedLine = line.trim();
//       if (trimmedLine.isEmpty) continue;
      
//       // Check for medicine names
//       for (var pattern in medicinePatterns) {
//         final regex = RegExp(pattern, caseSensitive: false);
//         if (regex.hasMatch(trimmedLine)) {
//           medicines.add(trimmedLine);
//           break;
//         }
//       }
      
//       // Check for medicine-like lines (contains strength)
//       if (strengthPattern.hasMatch(trimmedLine)) {
//         // Avoid adding random numbers, ensure it looks like medicine
//         if (trimmedLine.length > 3 && 
//             trimmedLine.length < 100 &&
//             !trimmedLine.contains(RegExp(r'^\d+$'))) {
//           medicines.add(trimmedLine);
//         }
//       }
//     }
    
//     return medicines.toList();
//   }
  
//   // Check if scanned text contains prescription indicators
//   static bool isPrescription(String text) {
//     final lowerText = text.toLowerCase();
    
//     final prescriptionIndicators = [
//       'dr.', 'doctor', 'prescription', 'rx', 'tablet',
//       'capsule', 'mg', 'mcg', 'ml', 'twice', 'daily',
//       'bd', 'tds', 'qid', 'after food', 'before food',
//     ];
    
//     int indicatorsFound = 0;
//     for (var indicator in prescriptionIndicators) {
//       if (lowerText.contains(indicator)) {
//         indicatorsFound++;
//       }
//     }
    
//     return indicatorsFound >= 3;
//   }
// }