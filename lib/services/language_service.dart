import 'package:flutter/material.dart';

class LanguageService extends ChangeNotifier {
  static final LanguageService _instance = LanguageService._internal();
  factory LanguageService() => _instance;
  LanguageService._internal();

  Locale _currentLocale = const Locale('en');

  Locale get currentLocale => _currentLocale;

  final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'app_title': 'OnlySands',
      'welcome': 'Welcome',
      'start_mission': 'Start Mission',
      'how_to_use': 'How to Use',
      'connect_bot': 'Connect Bot',
      'enter_ip': 'Enter Bot IP Address',
      'connect': 'Connect',
      'pick_points': 'Pick A & B on Map',
      'start_run': 'Start Run',
      'live_progress': 'Live Progress',
      'view_results': 'View Results',
      'abort': 'Abort',
      'settings': 'Settings',
      'language': 'Language',
      'step_1_title': 'Connect to Bot',
      'step_1_desc':
          'Enter the IP address of your OnlySands rover to establish a connection.',
      'step_2_title': 'Plan Your Route',
      'step_2_desc':
          'Select the starting point (A) and destination (B) on the map.',
      'step_3_title': 'Configure Segments',
      'step_3_desc':
          'Choose how many times the bot should stop to analyze the sand.',
      'step_4_title': 'Live Monitoring',
      'step_4_desc':
          'Watch the bot move in real-time and see photos as they are captured.',
      'success_title': 'Mission Complete',
      'success_desc': 'The bot has reached the destination successfully.',
    },
    'hi': {
      'app_title': 'OnlySands',
      'welcome': 'स्वागत है',
      'start_mission': 'मिशन शुरू करें',
      'how_to_use': 'कैसे उपयोग करें',
      'connect_bot': 'बॉट कनेक्ट करें',
      'enter_ip': 'बॉट आईपी दर्ज करें',
      'connect': 'कनेक्ट करें',
      'pick_points': 'मैप पर A और B चुनें',
      'start_run': 'रन शुरू करें',
      'live_progress': 'लाइव प्रगति',
      'view_results': 'परिणाम देखें',
      'abort': 'रद्द करें',
      'settings': 'सेटिंग्स',
      'language': 'भाषा',
      'step_1_title': 'बॉट से कनेक्ट करें',
      'step_1_desc':
          'कनेक्शन स्थापित करने के लिए अपने OnlySands रोवर का आईपी पता दर्ज करें।',
      'step_2_title': 'अपना मार्ग प्लान करें',
      'step_2_desc': 'मैप पर प्रारंभिक बिंदु (A) और गंतव्य (B) चुनें।',
      'step_3_title': 'खंड कॉन्फ़िगर करें',
      'step_3_desc':
          'चुनें कि बॉट को रेत का विश्लेषण करने के लिए कितनी बार रुकना चाहिए।',
      'step_4_title': 'लाइव निगरानी',
      'step_4_desc':
          'बॉट को रीयल-टाइम में चलते हुए देखें और फ़ोटो कैप्चर होते ही देखें।',
      'success_title': 'मिशन पूरा हुआ',
      'success_desc': 'बॉट सफलतापूर्वक गंतव्य तक पहुंच गया है।',
    },
    'mr': {
      'app_title': 'OnlySands',
      'welcome': 'स्वागत आहे',
      'start_mission': 'अभियान सुरू करा',
      'how_to_use': 'कसे वापरावे',
      'connect_bot': 'बॉट जोडा',
      'enter_ip': 'बॉट आयपी टाका',
      'connect': 'कनेक्ट',
      'pick_points': 'नकाशावर A आणि B निवडा',
      'start_run': 'रन सुरू करा',
      'live_progress': 'थेट प्रगती',
      'view_results': 'निकाल पहा',
      'abort': 'रद्द करा',
      'settings': 'सेटिंग्ज',
      'language': 'भाषा',
      'step_1_title': 'बॉट शी कनेक्ट करा',
      'step_1_desc':
          'कनेक्शन स्थापित करण्यासाठी आपल्या OnlySands रोव्हरचा IP पत्ता प्रविष्ट करा.',
      'step_2_title': 'मार्ग निश्चित करा',
      'step_2_desc': 'नकाशावर सुरुवातीचा बिंदू (A) आणि अंतिम बिंदू (B) निवडा.',
      'step_3_title': 'सेगमेंट्स निवडा',
      'step_3_desc':
          'वाळूचे विश्लेषण करण्यासाठी बॉटने किती वेळा थांबावे हे निवडा.',
      'step_4_title': 'थेट निरीक्षण',
      'step_4_desc': 'बॉटची हालचाल थेट पहा आणि फोटो येताच ते तपासा.',
      'success_title': 'अभियान पूर्ण',
      'success_desc': 'बॉट यशस्वीरित्या गंतव्यस्थानावर पोहोचला आहे.',
    },
  };

  void setLanguage(String languageCode) {
    if (_localizedValues.containsKey(languageCode)) {
      _currentLocale = Locale(languageCode);
      notifyListeners();
    }
  }

  String translate(String key) {
    return _localizedValues[_currentLocale.languageCode]?[key] ?? key;
  }
}
