/// Lightweight bilingual string table — deliberately NOT using the
/// flutter_intl/.arb codegen pipeline so the app builds without an extra
/// `flutter gen-l10n` step. Covers primary navigation and settings; extend
/// this map as more screens are translated.
class AppStrings {
  AppStrings(this.languageCode);
  final String languageCode;

  static const Map<String, Map<String, String>> _strings = {
    'jobs': {'en': 'Jobs', 'ta': 'வேலைகள்'},
    'for_you': {'en': 'For You', 'ta': 'உங்களுக்காக'},
    'applications': {'en': 'Applications', 'ta': 'விண்ணப்பங்கள்'},
    'profile': {'en': 'Profile', 'ta': 'சுயவிவரம்'},
    'resume': {'en': 'Resume', 'ta': 'ரெஸ்யூம்'},
    'saved_jobs': {'en': 'Saved Jobs', 'ta': 'சேமித்த வேலைகள்'},
    'safety_preferences': {'en': 'Safety Preferences', 'ta': 'பாதுகாப்பு விருப்பங்கள்'},
    'notifications': {'en': 'Notifications', 'ta': 'அறிவிப்புகள்'},
    'language': {'en': 'Language', 'ta': 'மொழி'},
    'logout': {'en': 'Logout', 'ta': 'வெளியேறு'},
    'skills_education': {'en': 'Skills & Education', 'ta': 'திறமைகள் & கல்வி'},
    'complete_profile': {'en': 'Complete your profile', 'ta': 'உங்கள் சுயவிவரத்தை நிரப்பவும்'},
    'get_started': {'en': 'GET STARTED', 'ta': 'தொடங்குங்கள்'},
    'skip': {'en': 'Skip', 'ta': 'தவிர்'},
  };

  String t(String key) => _strings[key]?[languageCode] ?? _strings[key]?['en'] ?? key;
}
