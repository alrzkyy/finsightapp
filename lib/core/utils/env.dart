import 'package:flutter_dotenv/flutter_dotenv.dart';

class Env {
  // Supabase Configuration
  static String get supabaseUrl {
    try {
      return dotenv.get('SUPABASE_URL');
    } catch (_) {
      return 'https://bupdzqbdbdlmepfkskbn.supabase.co';
    }
  }

  static String get supabaseKey {
    try {
      return dotenv.get('SUPABASE_KEY');
    } catch (_) {
      return '';
    }
  }

  // Gemini API Configuration
  static String get geminiKey {
    try {
      return dotenv.get('GEMINI_API_KEY');
    } catch (_) {
      return 'AIzaSyD4G0QvgHUnipDABmoNO098wJ7sJ5t1gn0'; // Fallback to provided key if env fails
    }
  }
}
