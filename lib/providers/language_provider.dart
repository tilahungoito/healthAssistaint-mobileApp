import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider with ChangeNotifier {
  static const String _languageKey = 'app_language';
  String _currentLanguage = 'en';

  LanguageProvider() {
    _loadLanguage();
  }

  String get currentLanguage => _currentLanguage;

  Map<String, String> get supportedLanguages => {
        'en': 'English',
        'am': 'አማርኛ (Amharic)',
        'ti': 'ትግርኛ (Tigrinya)',
      };

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLanguage = prefs.getString(_languageKey) ?? 'en';
    notifyListeners();
  }

  Future<void> setLanguage(String languageCode) async {
    if (!supportedLanguages.containsKey(languageCode)) return;

    _currentLanguage = languageCode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, languageCode);
    notifyListeners();
  }

  String translate(String key) {
    // Simple translation map - you can expand this
    final translations = {
      'en': {
        'health_analysis': 'Health Analysis',
        'health_facilities': 'Health Facilities',
        'health_history': 'Health History',
        'ai_doctor': 'AI Doctor',
        'body_scanner': 'Body Scanner',
        'malaria_detection': 'Malaria Detection',
        'settings': 'Settings',
        'about': 'About',
        'sign_in': 'Sign In',
        'sign_up': 'Sign Up',
        'sign_out': 'Sign Out',
        'email': 'Email',
        'password': 'Password',
        'name': 'Name',
        'analyze': 'Analyze',
        'loading': 'Loading...',
        'error': 'Error',
        'save': 'Save',
      },
      'am': {
        'health_analysis': 'ጤና ትንተና',
        'health_facilities': 'ጤና ተቋማት',
        'health_history': 'ጤና ታሪክ',
        'ai_doctor': 'AI ዶክተር',
        'body_scanner': 'የሰውነት ስካነር',
        'malaria_detection': 'ማላርያ ማስለጠን',
        'settings': 'ቅንብሮች',
        'about': 'ስለ',
        'sign_in': 'ግባ',
        'sign_up': 'ተመዝግብ',
        'sign_out': 'ውጣ',
        'email': 'ኢሜይል',
        'password': 'የይለፍ ቃል',
        'name': 'ስም',
        'analyze': 'ተንትን',
        'loading': 'በመጫን ላይ...',
        'error': 'ስህተት',
        'save': 'አስቀምጥ',
      },
      'ti': {
        'health_analysis': 'ንጹህ ትንተና',
        'health_facilities': 'ንጹህ ተቋማት',
        'health_history': 'ንጹህ ታሪኽ',
        'ai_doctor': 'AI ሓኪም',
        'body_scanner': 'ናይ ሰውነት ስካነር',
        'malaria_detection': 'ማላርያ ምልክት',
        'settings': 'ቅንብሮች',
        'about': 'ብዛዕባ',
        'sign_in': 'እተው',
        'sign_up': 'ተመዝግብ',
        'sign_out': 'ውጻእ',
        'email': 'ኢመይል',
        'password': 'ዓንቀጽ ቃል',
        'name': 'ስም',
        'analyze': 'ተንተን',
        'loading': 'ኣብ ምጽዓት...',
        'error': 'ጌጋ',
        'save': 'ኣስቀምጥ',
      },
    };

    return translations[_currentLanguage]?[key] ?? key;
  }
}

