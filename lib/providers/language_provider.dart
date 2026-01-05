import 'package:flutter/material.dart';

class LanguageProvider extends ChangeNotifier {
  Locale _currentLocale = const Locale('en');

  Locale get currentLocale => _currentLocale;

  void changeLanguage(String languageCode) {
    _currentLocale = Locale(languageCode);
    notifyListeners();
  }

  String translate(String key) {
    return _localizedValues[_currentLocale.languageCode]?[key] ?? key;
  }

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'app_title': 'SmartVegis',
      'login': 'Login',
      'register': 'Register',
      'welcome_back': 'Welcome Back,',
      'vendor_dashboard': 'Vendor Dashboard',
      'quick_actions': 'Quick Actions',
      'sales_distribution': 'Sales Distribution',
      'manage_inventory': 'Manage Inventory',
      'add_item': 'Add Item',
      'location': 'Location',
      'share': 'Share',
      'ai_market_anomalies': 'AI Market Anomalies',
      'select_role': 'Select Role',
      'buyer': 'I am a Buyer (User)',
      'seller': 'I am a Seller (Vendor)',
      'email': 'Email Address',
      'password': 'Password',
      'full_name': 'Full Name',
      'continue_google': 'Continue with Google',
      'new_user': 'New user? Create an account',
      'already_account': 'Already have an account? Login',
      'settings': 'Settings',
      'change_language': 'Change Language',
      'logout': 'Logout',
      'detected': 'Detected', 
      'confidence': 'Confidence',
      'analyze_image': 'Analyze Image (AI)',
    },
    'hi': {
      'app_title': 'स्मार्ट वेजिस',
      'login': 'लॉगिन',
      'register': 'रजिस्टर',
      'welcome_back': 'स्वागत है,',
      'vendor_dashboard': 'विक्रेता डैशबोर्ड',
      'quick_actions': 'त्वरित कार्य',
      'sales_distribution': 'बिक्री वितरण',
      'manage_inventory': 'इन्वेंटरी प्रबंधित करें',
      'add_item': 'सामान जोड़ें',
      'location': 'स्थान',
      'share': 'साझा करें',
      'ai_market_anomalies': 'AI बाज़ार विसंगतियाँ',
      'select_role': 'भूमिका चुनें',
      'buyer': 'मैं एक खरीदार हूँ (उपयोगकर्ता)',
      'seller': 'मैं एक विक्रेता हूँ (वेंडर)',
      'email': 'ईमेल पता',
      'password': 'पासवर्ड',
      'full_name': 'पूरा नाम',
      'continue_google': 'Google के साथ जारी रखें',
      'new_user': 'नया उपयोगकर्ता? खाता बनाएं',
      'already_account': 'क्या आपके पास पहले से एक खाता मौजूद है? लॉगिन',
      'settings': 'सेटिंग्स',
      'change_language': 'भाषा बदलें',
      'logout': 'लॉग आउट',
      'detected': 'पहचाना गया', 
      'confidence': 'विश्वास',
      'analyze_image': 'छवि का विश्लेषण करें (AI)',
    },
    'mr': {
      'app_title': 'स्मार्ट वेजिस',
      'login': 'लॉगिन',
      'register': 'नोंदणी करा',
      'welcome_back': 'स्वागत आहे,',
      'vendor_dashboard': 'विक्रेता डॅशबोर्ड',
      'quick_actions': 'जलद क्रिया',
      'sales_distribution': 'विक्री वितरण',
      'manage_inventory': 'इन्व्हेंटरी व्यवस्थापित करा',
      'add_item': 'वस्तू जोडा',
      'location': 'स्थान',
      'share': 'शेअर करा',
      'ai_market_anomalies': 'AI बाजार विसंगती',
      'select_role': 'भूमिका निवडा',
      'buyer': 'मी ग्राहक आहे (वापरकर्ता)',
      'seller': 'मी विक्रेता आहे (वेंडर)',
      'email': 'ईमेल पत्ता',
      'password': 'पासवर्ड',
      'full_name': 'पूर्ण नाव',
      'continue_google': 'Google सह सुरू ठेवा',
      'new_user': 'नवीन वापरकर्ता? खाते तयार करा',
      'already_account': 'आधीच खाते आहे? लॉगिन करा',
      'settings': 'सेटिंग्ज',
      'change_language': 'भाषा बदला',
      'logout': 'लॉग आउट',
      'detected': 'शोधले', 
      'confidence': 'आत्मविश्वास',
      'analyze_image': 'प्रतिमेचे विश्लेषण करा (AI)',
    },
  };
}
