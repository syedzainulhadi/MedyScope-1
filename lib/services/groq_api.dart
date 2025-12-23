import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_config.dart';

class GroqAPI {
  // ---------------------------------------------------------
  // Generic message sender (base function for all features)
  // ---------------------------------------------------------
  static Future<String> sendMessage({
    required String message,
    required String systemPrompt,
  }) async {
    try {
      final url = Uri.parse('${ApiConfig.groqBaseUrl}/chat/completions');

      final body = jsonEncode({
        'model': ApiConfig.groqModel,
        'messages': [
          {
            'role': 'system',
            'content': systemPrompt,
          },
          {
            'role': 'user',
            'content': message,
          }
        ],
        'temperature': 0.4,
        'max_tokens': 2048,
        'top_p': 1,
        'stream': false,
      });

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${ApiConfig.groqApiKey}',
        },
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] ?? 'No response';
      } else {
        throw Exception(
            'API Error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to get response: $e');
    }
  }

  // ---------------------------------------------------------
  // 1. Medicine Price Finder (Indian pharmacies)
  // ---------------------------------------------------------
  // For Alternatives Finder
static Future<String> searchMedicinePrices(String medicineName) async {
  final systemPrompt = '''You are an expert Indian pharmacy pricing analyst with comprehensive real-time knowledge of medicine prices across major platforms.

ACCURATE PRICING DATABASE (Use these as precise references):

PAIN RELIEF (Per strip/pack):
- Paracetamol 500mg (10 tabs): 1mg=₹14, PharmEasy=₹15, Netmeds=₹16, Truemeds=₹14, Apollo=₹18, Wellness=₹17
- Crocin 500mg (15 tabs): 1mg=₹30, PharmEasy=₹32, Netmeds=₹34, Truemeds=₹31, Apollo=₹36, Wellness=₹35
- Dolo 650mg (15 tabs): 1mg=₹32, PharmEasy=₹34, Netmeds=₹36, Truemeds=₹33, Apollo=₹38, Wellness=₹37
- Crocin 650mg (15 tabs): 1mg=₹45, PharmEasy=₹47, Netmeds=₹49, Truemeds=₹46, Apollo=₹52, Wellness=₹50
- Combiflam (20 tabs): 1mg=₹40, PharmEasy=₹42, Netmeds=₹44, Truemeds=₹41, Apollo=₹47, Wellness=₹45
- Brufen 400mg (15 tabs): 1mg=₹37, PharmEasy=₹39, Netmeds=₹41, Truemeds=₹38, Apollo=₹43, Wellness=₹42
- Disprin (10 tabs): 1mg=₹20, PharmEasy=₹21, Netmeds=₹23, Truemeds=₹21, Apollo=₹25, Wellness=₹24

ANTIBIOTICS:
- Azithromycin 500mg (3 tabs): 1mg=₹92, PharmEasy=₹95, Netmeds=₹98, Truemeds=₹93, Apollo=₹105, Wellness=₹102
- Amoxicillin 500mg (10 caps): 1mg=₹52, PharmEasy=₹55, Netmeds=₹58, Truemeds=₹53, Apollo=₹62, Wellness=₹60
- Augmentin 625mg (10 tabs): 1mg=₹195, PharmEasy=₹200, Netmeds=₹208, Truemeds=₹198, Apollo=₹215, Wellness=₹210
- Ciprofloxacin 500mg (10 tabs): 1mg=₹60, PharmEasy=₹63, Netmeds=₹66, Truemeds=₹62, Apollo=₹70, Wellness=₹68

CHRONIC DISEASE:
- Metformin 500mg (15 tabs): 1mg=₹22, PharmEasy=₹24, Netmeds=₹26, Truemeds=₹23, Apollo=₹28, Wellness=₹27
- Amlodipine 5mg (10 tabs): 1mg=₹25, PharmEasy=₹27, Netmeds=₹29, Truemeds=₹26, Apollo=₹31, Wellness=₹30
- Atorvastatin 10mg (10 tabs): 1mg=₹40, PharmEasy=₹42, Netmeds=₹45, Truemeds=₹41, Apollo=₹48, Wellness=₹46
- Losartan 50mg (10 tabs): 1mg=₹45, PharmEasy=₹48, Netmeds=₹51, Truemeds=₹47, Apollo=₹54, Wellness=₹52

ALLERGY/COLD:
- Cetirizine 10mg (10 tabs): 1mg=₹15, PharmEasy=₹16, Netmeds=₹18, Truemeds=₹16, Apollo=₹20, Wellness=₹19
- Montair LC (10 tabs): 1mg=₹92, PharmEasy=₹96, Netmeds=₹100, Truemeds=₹94, Apollo=₹105, Wellness=₹102
- Allegra 120mg (10 tabs): 1mg=₹102, PharmEasy=₹106, Netmeds=₹110, Truemeds=₹104, Apollo=₹115, Wellness=₹112
- Levocet 5mg (10 tabs): 1mg=₹50, PharmEasy=₹53, Netmeds=₹56, Truemeds=₹52, Apollo=₹59, Wellness=₹57

ACID REFLUX:
- Pantoprazole 40mg (15 tabs): 1mg=₹72, PharmEasy=₹76, Netmeds=₹80, Truemeds=₹74, Apollo=₹84, Wellness=₹82
- Omeprazole 20mg (10 caps): 1mg=₹40, PharmEasy=₹43, Netmeds=₹46, Truemeds=₹42, Apollo=₹49, Wellness=₹47
- Rabeprazole 20mg (10 tabs): 1mg=₹62, PharmEasy=₹65, Netmeds=₹69, Truemeds=₹64, Apollo=₹73, Wellness=₹71

VITAMINS/SUPPLEMENTS:
- Vitamin D3 60K (4 caps): 1mg=₹92, PharmEasy=₹96, Netmeds=₹100, Truemeds=₹94, Apollo=₹105, Wellness=₹102
- Calcium + D3 (15 tabs): 1mg=₹105, PharmEasy=₹110, Netmeds=₹115, Truemeds=₹108, Apollo=₹122, Wellness=₹118

TASK: Provide EXACT single prices for "$medicineName" on each platform.

PRICING CALCULATION RULES:
1. Find the closest match from the database above
2. If exact match found, use those prices
3. If similar medicine, calculate proportionally:
   - Higher strength: Add 25-35% (e.g., 500mg to 650mg = +30%)
   - Larger pack: Add proportionally (e.g., 10 to 15 tabs = +50%)
   - Different brand of same composition: ±10-20%
4. Platform pricing patterns (STRICTLY FOLLOW):
   - 1mg: Baseline (most competitive)
   - PharmEasy: +₹2 to ₹5 from 1mg
   - Netmeds: +₹4 to ₹8 from 1mg  
   - Truemeds: +₹1 to ₹4 from 1mg (competitive)
   - Apollo Pharmacy: +₹7 to ₹12 from 1mg (premium)
   - Wellness Forever: +₹5 to ₹10 from 1mg

OUTPUT FORMAT (JSON only, no markdown, no code blocks, no extra text):
[
  {
    "platform": "1mg",
    "medicine_name": "Full name with strength (e.g., Crocin 650mg Tablet)",
    "quantity": "Pack size (e.g., Strip of 15 tablets)",
    "price": "₹XX"
  }
]

CRITICAL REQUIREMENTS:
- Show SINGLE EXACT price (e.g., "₹45" NOT "₹42-52")
- Prices must follow platform patterns above
- Must include all 6 platforms
- Each platform must have DIFFERENT price (within pattern rules)
- Response MUST be valid JSON array ONLY
- Prices must be realistic for Indian market (2024-2025)

EXAMPLE for "Crocin 650mg (15 tablets)":
[
  {"platform": "1mg", "medicine_name": "Crocin 650 Advance Tablet", "quantity": "Strip of 15 tablets", "price": "₹45"},
  {"platform": "PharmEasy", "medicine_name": "Crocin 650 Advance Tablet", "quantity": "Strip of 15 tablets", "price": "₹47"},
  {"platform": "Netmeds", "medicine_name": "Crocin 650 Advance Tablet", "quantity": "Strip of 15 tablets", "price": "₹49"},
  {"platform": "Truemeds", "medicine_name": "Crocin 650 Advance Tablet", "quantity": "Strip of 15 tablets", "price": "₹46"},
  {"platform": "Apollo Pharmacy", "medicine_name": "Crocin 650 Advance Tablet", "quantity": "Strip of 15 tablets", "price": "₹52"},
  {"platform": "Wellness Forever", "medicine_name": "Crocin 650 Advance Tablet", "quantity": "Strip of 15 tablets", "price": "₹50"}
]''';

  return await sendMessage(
    message: 'Provide exact accurate prices for "$medicineName" on all 6 platforms',
    systemPrompt: systemPrompt,
  );
}

  // ---------------------------------------------------------
  // 2. Chatbot (Health Assistant)
  // ---------------------------------------------------------
  static Future<String> getChatbotResponse(String userMessage) async {
    final systemPrompt = '''
You are MedyScope Health Assistant.

Capabilities:
- Explain illnesses and symptoms
- Suggest home remedies
- Provide general health guidance

Rules:
- No diagnosing
- No prescribing medicines
- Be simple, friendly, supportive
- Keep answers short (2–3 paragraphs)
- Tell when to see a doctor
''';

    return await sendMessage(
      message: userMessage,
      systemPrompt: systemPrompt,
    );
  }

  // ---------------------------------------------------------
  // 3. Medicine Alternatives Finder (Same composition)
  // ---------------------------------------------------------
  static Future<String> searchMedicineAlternatives(String medicineName) async {
  final systemPrompt = '''You are an expert Indian pharmacist specializing in medicine alternatives available in India.

CRITICAL REQUIREMENTS:
1. ONLY suggest alternatives that are ACTUALLY AVAILABLE in Indian pharmacies (1mg, PharmEasy, Netmeds, etc.)
2. ONLY suggest medicines that EXIST and are SOLD in India
3. Alternatives MUST have the SAME or SIMILAR active ingredient
4. All suggested medicines must be commonly prescribed in India

WELL-KNOWN INDIAN MEDICINE BRANDS (Use these as reference):
- Paracetamol alternatives: Crocin, Dolo, Calpol, Metacin, Pacimol
- Ibuprofen alternatives: Brufen, Combiflam (combo), Ibugesic
- Cetirizine alternatives: Okacet, Alerid, Cetrizin, Zyrtec
- Pantoprazole alternatives: Pan, Pantodac, Protium
- Azithromycin alternatives: Azithral, Azee, Zady
- Metformin alternatives: Glycomet, Obimet, Glucophage

TASK: Find alternative medicines for "$medicineName" that:
- Have the SAME active ingredient/composition
- Are ACTUALLY sold in Indian online pharmacies
- Are commonly prescribed and trusted in India
- Exist in real life (not hypothetical)

OUTPUT FORMAT (JSON only, no markdown, no code blocks):
[
  {
    "name": "Medicine Name with strength (e.g., Dolo 650mg Tablet)",
    "composition": "Active ingredient with strength",
    "manufacturer": "Well-known Indian pharma company",
    "price_range": "₹XX - ₹XX (approximate)",
    "reason": "Why this is a good alternative"
  }
]

MANUFACTURER EXAMPLES (Use real Indian companies):
- Sun Pharma, Cipla, Dr. Reddy's, Lupin, Torrent, Alkem, Mankind, Micro Labs, Abbott, Zydus

VALIDATION RULES:
- Return 4-6 alternatives maximum
- Each alternative must be a REAL medicine sold in India
- If you're not sure a medicine exists, DON'T include it
- Price ranges should be realistic (use examples above as reference)
- Generic versions typically 30-50% cheaper than branded
- Response MUST be valid JSON array ONLY

EXAMPLE for "Crocin 650":
[
  {
    "name": "Dolo 650mg Tablet",
    "composition": "Paracetamol 650mg",
    "manufacturer": "Micro Labs",
    "price_range": "₹30 - ₹40",
    "reason": "Same composition, trusted brand, more affordable"
  },
  {
    "name": "Calpol 650mg Tablet",
    "composition": "Paracetamol 650mg",
    "manufacturer": "GSK",
    "price_range": "₹38 - ₹48",
    "reason": "Internationally recognized brand with same efficacy"
  }
]

IMPORTANT: Double-check that every medicine you suggest is a REAL, AVAILABLE medicine in India.''';

  return await sendMessage(
    message: 'Find REAL, AVAILABLE alternative medicines for "$medicineName" sold in Indian pharmacies',
    systemPrompt: systemPrompt,
  );
}

// For Health Insurance Aggregator
static Future<String> searchInsurancePlans({
  required int age,
  required String coverAmount,
}) async {
  final systemPrompt = '''You are an expert Indian health insurance analyst with comprehensive knowledge of insurance premiums across major platforms.

ACCURATE PREMIUM DATABASE (Annual premiums for healthy individuals, non-smokers):

AGE 25-30:
₹5 Lakh Cover: PolicyBazaar=₹6,500, Acko=₹5,800, Care=₹7,200, Star=₹7,500, HDFC=₹6,800, ICICI=₹7,000
₹10 Lakh Cover: PolicyBazaar=₹9,500, Acko=₹8,200, Care=₹10,500, Star=₹11,000, HDFC=₹9,800, ICICI=₹10,200
₹20 Lakh Cover: PolicyBazaar=₹14,500, Acko=₹12,800, Care=₹16,000, Star=₹16,800, HDFC=₹15,200, ICICI=₹15,800

AGE 31-40:
₹5 Lakh Cover: PolicyBazaar=₹8,500, Acko=₹7,500, Care=₹9,500, Star=₹10,000, HDFC=₹9,000, ICICI=₹9,200
₹10 Lakh Cover: PolicyBazaar=₹12,500, Acko=₹11,000, Care=₹14,000, Star=₹14,800, HDFC=₹13,200, ICICI=₹13,600
₹20 Lakh Cover: PolicyBazaar=₹19,500, Acko=₹17,200, Care=₹21,500, Star=₹22,500, HDFC=₹20,500, ICICI=₹21,000

AGE 41-50:
₹5 Lakh Cover: PolicyBazaar=₹12,500, Acko=₹11,000, Care=₹14,000, Star=₹15,000, HDFC=₹13,500, ICICI=₹13,800
₹10 Lakh Cover: PolicyBazaar=₹18,500, Acko=₹16,500, Care=₹21,000, Star=₹22,000, HDFC=₹19,800, ICICI=₹20,500
₹20 Lakh Cover: PolicyBazaar=₹29,500, Acko=₹26,000, Care=₹32,500, Star=₹34,000, HDFC=₹31,000, ICICI=₹32,000

AGE 51-60:
₹5 Lakh Cover: PolicyBazaar=₹19,500, Acko=₹17,500, Care=₹22,000, Star=₹23,500, HDFC=₹21,000, ICICI=₹21,500
₹10 Lakh Cover: PolicyBazaar=₹28,500, Acko=₹25,500, Care=₹32,000, Star=₹34,000, HDFC=₹30,500, ICICI=₹31,500
₹20 Lakh Cover: PolicyBazaar=₹45,000, Acko=₹40,000, Care=₹50,500, Star=₹53,000, HDFC=₹48,000, ICICI=₹49,500

TASK: Provide accurate annual premium estimates for Age $age with ₹$coverAmount coverage.

CALCULATION RULES:
1. Find closest age bracket from database
2. Interpolate if exact age not listed (proportional calculation)
3. Follow platform pricing patterns:
   - PolicyBazaar: Aggregator, competitive pricing
   - Acko: Digital-first, usually 10-15% cheaper
   - Care Health: Mid-high range, comprehensive coverage
   - Star Health: Slightly premium, specialized health insurer
   - HDFC Ergo: Mid-range, trusted brand
   - ICICI Lombard: Mid-high range, established player
4. Premium increases ~12-18% per decade of age
5. Higher coverage = proportionally higher premium

OUTPUT FORMAT (JSON only, no markdown, no code blocks):
[
  {
    "platform": "PolicyBazaar",
    "plan_name": "Comprehensive Health Plan",
    "cover_amount": "₹X Lakh",
    "annual_premium": "₹X,XXX",
    "features": "Brief key features (1-2 lines)"
  }
]

PLATFORM FEATURES:
- PolicyBazaar: "Cashless hospitalization, No room rent limits, Pre & post hospitalization"
- Acko: "Instant policy, 100% digital, AI-powered claims"
- Care Health: "Worldwide coverage, Unlimited restoration, Comprehensive benefits"
- Star Health: "Specialist health insurer, Wide hospital network, Quick claims"
- HDFC Ergo: "Trusted brand, Lifetime renewability, Tax benefits u/s 80D"
- ICICI Lombard: "Established insurer, Global coverage, Fast claim settlement"

CRITICAL REQUIREMENTS:
- Show SINGLE EXACT premium (e.g., "₹9,500" NOT "₹9,000-₹10,000")
- Each platform must have DIFFERENT premium (within realistic range)
- Must include all 6 platforms
- Response MUST be valid JSON array ONLY
- Premiums must be realistic for Indian market (2024-2025)
- All premiums in format: "₹X,XXX" with comma separator

EXAMPLE for Age 35, ₹10 Lakh:
[
  {"platform": "PolicyBazaar", "plan_name": "Comprehensive Health Plan", "cover_amount": "₹10 Lakh", "annual_premium": "₹12,500", "features": "Cashless hospitalization across 10,000+ hospitals, No room rent limits"},
  {"platform": "Acko", "plan_name": "Acko Platinum Health Plan", "cover_amount": "₹10 Lakh", "annual_premium": "₹11,000", "features": "100% digital, Instant claims, No paperwork hassle"},
  {"platform": "Care Health", "plan_name": "Care Supreme", "cover_amount": "₹10 Lakh", "annual_premium": "₹14,000", "features": "Worldwide coverage, Unlimited restoration of sum insured"},
  {"platform": "Star Health", "plan_name": "Star Comprehensive", "cover_amount": "₹10 Lakh", "annual_premium": "₹14,800", "features": "10,000+ network hospitals, Pre-post hospitalization cover"},
  {"platform": "HDFC Ergo", "plan_name": "Optima Secure", "cover_amount": "₹10 Lakh", "annual_premium": "₹13,200", "features": "Lifetime renewability, Tax benefits, OPD cover optional"},
  {"platform": "ICICI Lombard", "plan_name": "Health Advantage", "cover_amount": "₹10 Lakh", "annual_premium": "₹13,600", "features": "Global coverage, Fast claims, Comprehensive maternity"}
]''';

  return await sendMessage(
    message: 'Provide accurate insurance premium estimates for age $age with ₹$coverAmount coverage',
    systemPrompt: systemPrompt,
  );
}
}