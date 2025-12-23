import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  // Groq API Key
  static String get groqApiKey => dotenv.env['GROQ_API_KEY'] ?? '';

  // Base URL
  static const String groqBaseUrl = 'https://api.groq.com/openai/v1';

  // Recommended model for chat + medicine search
  static const String groqModel = 'llama-3.1-8b-instant';

  // Other available Groq models:
  // static const String llama70b = 'llama-3.1-70b-versatile';
  // static const String gemma9b = 'gemma2-9b-it';
  // static const String mixtral = 'mixtral-8x7b-32768';
}
