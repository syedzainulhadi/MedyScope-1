// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:flutter_dotenv/flutter_dotenv.dart';
// import 'package:medyscope/core/constants/api_config.dart';

// class ChatbotApi {
//   // ⚠️ FREE: Uses Groq API with your key from .env
//   static Future<String> getResponse(String userMessage) async {
//     try {
//       // Get your Groq API key from .env file
//       final apiKey = dotenv.get('GROQ_API_KEY');
      
//       if (apiKey.isEmpty) {
//         print('⚠️ Groq API key not found in .env file');
//         return _getLocalResponse(userMessage);
//       }
      
//       final response = await http.post(
//         Uri.parse(ApiConfig.groqApi),
//         headers: {
//           'Content-Type': 'application/json',
//           'Authorization': 'Bearer $apiKey',
//         },
//         body: json.encode({
//           'model': ApiConfig.groqModels[0], // 'llama3-8b-8192'
//           'messages': [
//             {
//               'role': 'system',
//               'content': '''You are MedyScope, a medical assistant app. 
//               Provide helpful health information and home remedies.
//               IMPORTANT: Always mention "Consult a doctor for medical advice".
//               Keep responses concise and practical.''',
//             },
//             {
//               'role': 'user',
//               'content': userMessage,
//             }
//           ],
//           'max_tokens': 500,
//           'temperature': 0.7,
//         }),
//       );

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return data['choices'][0]['message']['content'];
//       } else {
//         print('❌ Groq API error: ${response.statusCode} - ${response.body}');
//         return _getLocalResponse(userMessage);
//       }
//     } catch (e) {
//       print('❌ Chatbot error: $e');
//       return _getLocalResponse(userMessage);
//     }
//   }

//   // Local fallback responses (100% FREE, works offline)
//   static String _getLocalResponse(String userMessage) {
//     final lower = userMessage.toLowerCase();
    
//     // Common health queries database
//     final Map<String, String> healthDatabase = {
//       // Fever & Pain
//       'fever': '''**Fever Management:**
// 1. Rest and drink plenty of fluids (water, ORS)
// 2. Take Paracetamol (Dolo 650) every 6-8 hours if needed
// 3. Lukewarm sponge baths
// 4. Wear light, cotton clothing

// **When to see doctor:**
// • Fever above 103°F (39.4°C)
// • Lasts more than 3 days
// • Accompanied by rash or severe headache
// • In children under 3 months''',

//       'headache': '''**Headache Relief:**
// 1. Rest in a quiet, dark room
// 2. Cold compress on forehead
// 3. Stay hydrated
// 4. Gentle neck and shoulder stretches

// **Medicines:** Paracetamol or Ibuprofen (with food)

// **Emergency signs:** Sudden severe headache, vision changes, or after injury''',

//       // Cold & Cough
//       'cough': '''**Cough & Cold Relief:**
// 1. Honey with warm water (adults only)
// 2. Steam inhalation with eucalyptus oil
// 3. Salt water gargle for sore throat
// 4. Stay hydrated with warm fluids

// **Medicines you can consider:**
// • For dry cough: Cough suppressants
// • For wet cough: Expectorants
// • For allergies: Cetirizine

// **See doctor if:** Cough persists >2 weeks or with high fever''',

//       'cold': '''**Common Cold Care:**
// 1. Rest and plenty of fluids
// 2. Warm soups and herbal teas
// 3. Steam inhalation
// 4. Vitamin C rich foods

// **Duration:** Usually 7-10 days

// **Prevention:** Hand washing, avoid close contact''',

//       // Stomach Issues
//       'stomach pain': '''**Stomach Pain Relief:**
// 1. Ginger or peppermint tea
// 2. Avoid spicy, oily foods
// 3. BRAT diet: Bananas, Rice, Applesauce, Toast
// 4. Small, frequent meals

// **Medicines:** Antacids (for acidity), Loperamide (for diarrhea)

// **Emergency:** Severe pain, vomiting blood, black stools''',

//       'acidity': '''**Acidity/Heartburn Relief:**
// 1. Avoid lying down after meals
// 2. Eat smaller portions
// 3. Avoid triggers: coffee, alcohol, spicy food
// 4. Elevate head while sleeping

// **Medicines:** Antacids (Digene, Gelusil), Ranitidine

// **Chronic issues:** Consult doctor for proper diagnosis''',

//       // Allergies
//       'allergy': '''**Allergy Management:**
// 1. Identify and avoid triggers
// 2. Cold compress for itching
// 3. Wear cotton clothes
// 4. Keep windows closed during high pollen

// **Medicines:** Antihistamines (Cetirizine, Fexofenadine)

// **Emergency:** Difficulty breathing or swelling - seek immediate help''',

//       // Diabetes
//       'diabetes': '''**Diabetes Management:**
// 1. Regular blood sugar monitoring
// 2. Balanced diet with complex carbs
// 3. Regular exercise (30 mins daily)
// 4. Take medications as prescribed

// **NEVER stop medications without doctor's advice**

// **Emergency signs:** Extreme thirst, frequent urination, fatigue''',
//     };

//     // Find matching response
//     for (var key in healthDatabase.keys) {
//       if (lower.contains(key)) {
//         return '''${healthDatabase[key]}

// **⚠️ Medical Disclaimer:** This is general information only. 
// Always consult a qualified healthcare professional for medical advice.''';
//       }
//     }

//     // Default response
//     return '''I'm MedyScope, your health assistant. I can help with information about:

// • **Common illnesses:** Fever, cold, cough, headache
// • **Home remedies:** Natural treatments and self-care
// • **Medicine information:** General guidance on common medicines
// • **When to see a doctor:** Warning signs to watch for

// **What specific health concern would you like to discuss?**

// **⚠️ Important:** I provide general information only. For medical advice, please consult a doctor.''';
//   }
// }