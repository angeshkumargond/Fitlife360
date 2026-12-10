/// Localization engine supporting English, Hindi, and Hinglish at launch,
/// and structured for Bengali, Marathi, Tamil, Telugu, Gujarati, and Punjabi.
class SupportedLanguage {
  final String code;
  final String nativeLabel;
  final bool isLaunchReady;

  const SupportedLanguage({
    required this.code,
    required this.nativeLabel,
    required this.isLaunchReady,
  });
}

class AppLocalizations {
  final String languageCode;

  const AppLocalizations(this.languageCode);

  static const List<SupportedLanguage> supportedLanguages = [
    SupportedLanguage(code: 'en', nativeLabel: 'English', isLaunchReady: true),
    SupportedLanguage(code: 'hi', nativeLabel: 'हिन्दी (Hindi)', isLaunchReady: true),
    SupportedLanguage(code: 'hinglish', nativeLabel: 'Hinglish', isLaunchReady: true),
    SupportedLanguage(code: 'bn', nativeLabel: 'বাংলা (Bengali)', isLaunchReady: false),
    SupportedLanguage(code: 'mr', nativeLabel: 'मराठी (Marathi)', isLaunchReady: false),
    SupportedLanguage(code: 'ta', nativeLabel: 'தமிழ் (Tamil)', isLaunchReady: false),
    SupportedLanguage(code: 'te', nativeLabel: 'తెలుగు (Telugu)', isLaunchReady: false),
    SupportedLanguage(code: 'gu', nativeLabel: 'ગુજરાતી (Gujarati)', isLaunchReady: false),
    SupportedLanguage(code: 'pa', nativeLabel: 'ਪੰਜਾਬੀ (Punjabi)', isLaunchReady: false),
  ];

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'app_name': 'FITLIFE 360',
      'tagline': 'Your Personal Fitness Coach – Anytime, Anywhere.',
      'tab_home': 'Home',
      'tab_workouts': 'Workouts',
      'tab_coach': 'AI Coach',
      'tab_progress': 'Progress',
      'tab_profile': 'Profile',
      'home_mode': 'Home Mode',
      'gym_mode': 'Gym Mode',
      'todays_workout': "Today's Workout",
      'start_workout': 'Start Workout',
      'steps_today': 'Steps Today',
      'calories_intake': 'Nutrition Intake',
      'water_intake': 'Water Intake',
      'active_challenges': 'Active Challenges',
      'emergency_stop': 'Emergency Stop (Pain / Dizziness)',
      'medical_disclaimer':
          'FITLIFE 360 provides general fitness guidance and is not a medical diagnosis.',
    },
    'hi': {
      'app_name': 'FITLIFE 360',
      'tagline': 'आपका पर्सनल फिटनेस कोच – कभी भी, कहीं भी।',
      'tab_home': 'होम',
      'tab_workouts': 'वर्कआउट',
      'tab_coach': 'AI कोच',
      'tab_progress': 'प्रगति',
      'tab_profile': 'प्रोफाइल',
      'home_mode': 'होम मोड',
      'gym_mode': 'जिम मोड',
      'todays_workout': 'आज का वर्कआउट',
      'start_workout': 'वर्कआउट शुरू करें',
      'steps_today': 'आज के कदम',
      'calories_intake': 'आज का पोषण',
      'water_intake': 'पानी का सेवन',
      'active_challenges': 'सक्रिय चैलेंज',
      'emergency_stop': 'आपातकालीन रोक (दर्द / चक्कर)',
      'medical_disclaimer':
          'FITLIFE 360 केवल सामान्य फिटनेस मार्गदर्शन देता है, यह चिकित्सकीय सलाह नहीं है।',
    },
    'hinglish': {
      'app_name': 'FITLIFE 360',
      'tagline': 'Aapka Personal Fitness Coach – Kabhi Bhi, Kahin Bhi.',
      'tab_home': 'Home',
      'tab_workouts': 'Workouts',
      'tab_coach': 'AI Coach',
      'tab_progress': 'Progress',
      'tab_profile': 'Profile',
      'home_mode': 'Home Mode',
      'gym_mode': 'Gym Mode',
      'todays_workout': 'Aaj Ka Workout',
      'start_workout': 'Workout Shuru Karein',
      'steps_today': 'Aaj Ke Steps',
      'calories_intake': 'Aaj Ka Nutrition',
      'water_intake': 'Paani Intake',
      'active_challenges': 'Active Challenges',
      'emergency_stop': 'Emergency Stop (Dard / Chakkar)',
      'medical_disclaimer':
          'FITLIFE 360 sirf general fitness guidance ke liye hai, medical diagnosis ke liye nahi.',
    },
  };

  String t(String key) {
    final table = _strings[languageCode] ?? _strings['en']!;
    return table[key] ?? _strings['en']![key] ?? key;
  }
}
