import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider with ChangeNotifier {
  String _currentLanguage = 'English';
  ThemeMode _themeMode = ThemeMode.light;
  double _fontSizeMultiplier = 1.0;
  bool _notificationsEnabled = true;

  // Persistent stats
  int _versesRead = 0;
  int _chaptersRead = 0;
  
  // Bookmarks persistence
  List<String> _bookmarkedVerses = [];
  
  // Reading History persistence
  List<String> _readingHistory = [];

  String get currentLanguage => _currentLanguage;
  ThemeMode get themeMode => _themeMode;
  double get fontSizeMultiplier => _fontSizeMultiplier;
  bool get notificationsEnabled => _notificationsEnabled;
  int get versesRead => _versesRead;
  int get chaptersRead => _chaptersRead;
  int get favoritesCount => _bookmarkedVerses.length;
  List<String> get bookmarkedVerses => _bookmarkedVerses;
  List<String> get readingHistory => _readingHistory;

  LanguageProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLanguage = prefs.getString('selected_language') ?? 'English';
    _themeMode = ThemeMode.values[prefs.getInt('theme_mode') ?? ThemeMode.light.index];
    _fontSizeMultiplier = prefs.getDouble('font_size_multiplier') ?? 1.0;
    _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
    
    // Initialize with 0 or saved values
    _versesRead = prefs.getInt('verses_read') ?? 0;
    _chaptersRead = prefs.getInt('chapters_read') ?? 0;
    _bookmarkedVerses = prefs.getStringList('bookmarked_verses') ?? [];
    _readingHistory = prefs.getStringList('reading_history') ?? [];
    
    notifyListeners();
  }

  bool isVerseBookmarked(int chapter, int verse) {
    return _bookmarkedVerses.contains('$chapter.$verse');
  }

  Future<void> toggleBookmark(int chapter, int verse) async {
    final id = '$chapter.$verse';
    if (_bookmarkedVerses.contains(id)) {
      _bookmarkedVerses.remove(id);
    } else {
      _bookmarkedVerses.add(id);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('bookmarked_verses', _bookmarkedVerses);
    notifyListeners();
  }

  Future<void> addToReadingHistory(int chapter, int verse) async {
    final id = '$chapter.$verse';
    
    // Only add if not already the most recent entry
    if (_readingHistory.isEmpty || _readingHistory.first != id) {
      _readingHistory.insert(0, id);
      if (_readingHistory.length > 50) _readingHistory.removeLast();
      
      // Update verses read count
      _versesRead++;
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('reading_history', _readingHistory);
      await prefs.setInt('verses_read', _versesRead);
      notifyListeners();
    }
  }
  
  Future<void> incrementChaptersRead() async {
    _chaptersRead++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('chapters_read', _chaptersRead);
    notifyListeners();
  }

  Future<void> changeLanguage(String newLanguage) async {
    _currentLanguage = newLanguage;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_language', newLanguage);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_mode', mode.index);
    notifyListeners();
  }

  Future<void> setFontSizeMultiplier(double multiplier) async {
    _fontSizeMultiplier = multiplier;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('font_size_multiplier', multiplier);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', enabled);
    notifyListeners();
  }

  String translate(String key) {
    final Map<String, Map<String, String>> translations = {
      'English': {
        'app_title': 'Gita Guide',
        'good_morning': 'Good Morning,',
        'last_read': 'LAST READ',
        'continue_reading': 'CONTINUE READING',
        'todays_shloka': "TODAY'S SHLOKA",
        'chapters': 'Chapters',
        'home': 'Home',
        'search': 'Search',
        'profile': 'Profile',
        'settings': 'Settings',
        'about_us': 'About Us',
        'developer_page': 'Developer Page',
        'logout': 'Logout',
        'welcome_back': 'Welcome Back',
        'create_account': 'Create Account',
        'email': 'Email Address',
        'password': 'Password',
        'login': 'LOGIN',
        'signup': 'SIGN UP',
        'language': 'Language',
        'verses': 'Verses',
        'translation': 'Translation',
        'commentary': 'Commentary',
        'my_profile': 'My Profile',
        'edit_profile': 'Edit Profile',
        'my_bookmarks': 'My Bookmarks',
        'reading_history': 'Reading History',
        'verses_read': 'Verses Read',
        'chapters_stat': 'Chapters',
        'favorites_stat': 'Favorites',
        'bookmark_added': 'Verse bookmarked successfully',
        'bookmark_removed': 'Bookmark removed',
        'no_bookmarks': 'No bookmarks yet',
        'no_history': 'No reading history yet',
        'save': 'Save',
        'cancel': 'Cancel',
        'profile_updated': 'Profile updated successfully',
        'ai_chatbot': 'AI Chatbot',
        'listen': 'Listen',
        'pause': 'Pause',
        'next_verse': 'Next Verse',
        'previous_verse': 'Previous Verse',
        'hindi': 'Hindi',
        'gujarati': 'Gujarati',
        'resume_listening': 'Resume Listening',
        'last_listened': 'You listened until',
        'continue_listening_q': 'Continue listening?',
        'resume_playback': 'RESUME PLAYBACK',
        'unified_player_title': 'Bhagavad Gita Unified Player',
        'start_listening': 'Start Listening to All Verses',
        'all_verses_range': 'Chapter 1 to 18 (700 Verses)',
        'situations': 'Guidance by Situation',
        'stress': 'Stress',
        'confusion': 'Confusion',
        'fear': 'Fear',
        'anger': 'Anger',
        'motivation': 'Lack of Motivation',
        'academic': 'Academic Pressure',
        'career': 'Career Confusion',
        'philosophical_guidance': 'Philosophical Guidance:',
        'practical_advice': 'Practical Advice:',
        'got_it': 'Got it',
      },
      'Hindi': {
        'app_title': 'गीता मार्गदर्शिका',
        'good_morning': 'सुप्रभात,',
        'last_read': 'पिछली बार पढ़ा',
        'continue_reading': 'पढ़ना जारी रखें',
        'todays_shloka': 'आज का श्लोक',
        'chapters': 'अध्याय',
        'home': 'होम',
        'search': 'खोज',
        'profile': 'प्रोफ़ाइल',
        'settings': 'सेटिंग्स',
        'about_us': 'हमारे बारे में',
        'developer_page': 'डेवलपर पेज',
        'logout': 'लॉगआउट',
        'welcome_back': 'स्वागत है',
        'create_account': 'खाता बनाएं',
        'email': 'ईमेल पता',
        'password': 'पासवर्ड',
        'login': 'लॉगिन',
        'signup': 'साइन अप',
        'language': 'भाषा',
        'verses': 'श्लोक',
        'translation': 'अनुवाद',
        'commentary': 'टीका',
        'my_profile': 'मेरी प्रोफ़ाइल',
        'edit_profile': 'प्रोफ़ाइल संपादित करें',
        'my_bookmarks': 'मेरे बुकमार्क',
        'reading_history': 'पठन इतिहास',
        'verses_read': 'पढ़े गए श्लोक',
        'chapters_stat': 'अध्याय',
        'favorites_stat': 'पसंदीदा',
        'bookmark_added': 'श्लोक सफलतापूर्वक बुकमार्क किया गया',
        'bookmark_removed': 'बुकमार्क हटा दिया गया',
        'no_bookmarks': 'अभी तक कोई बुकमार्क नहीं',
        'no_history': 'अभी तक कोई पठन इतिहास नहीं',
        'save': 'सहेजें',
        'cancel': 'रद्द करें',
        'profile_updated': 'प्रोफ़ाइल सफलतापूर्वक अपडेट की गई',
        'ai_chatbot': 'AI चैटबॉट',
        'listen': 'सुनें',
        'pause': 'रोकें',
        'next_verse': 'अगला श्लोक',
        'previous_verse': 'पिछला श्लोक',
        'hindi': 'हिंदी',
        'gujarati': 'गुजराती',
        'resume_listening': 'सुनना फिर से शुरू करें',
        'last_listened': 'आपने यहाँ तक सुना था',
        'continue_listening_q': 'सुनना जारी रखें?',
        'resume_playback': 'फिर से चलाएं',
        'unified_player_title': 'भगवद गीता एकीकृत प्लेयर',
        'start_listening': 'सभी श्लोक सुनना शुरू करें',
        'all_verses_range': 'अध्याय 1 से 18 (700 श्लोक)',
        'situations': 'स्थिति के अनुसार मार्गदर्शन',
        'stress': 'तनाव',
        'confusion': 'भ्रम',
        'fear': 'डर',
        'anger': 'क्रोध',
        'motivation': 'प्रेरणा की कमी',
        'academic': 'अकादमिक दबाव',
        'career': 'करियर का भ्रम',
        'philosophical_guidance': 'दार्शनिक मार्गदर्शन:',
        'practical_advice': 'व्यावहारिक सलाह:',
        'got_it': 'समझ गया',
      },
      'Gujarati': {
        'app_title': 'ગીતા માર્ગદર્શિકા',
        'good_morning': 'સુપ્રભાત,',
        'last_read': 'છેલ્લે વાંચેલું',
        'continue_reading': 'વાંચવાનું ચાલુ રાખો',
        'todays_shloka': 'આજનો શ્લોક',
        'chapters': 'અધ્યાય',
        'home': 'હોમ',
        'search': 'શોધ',
        'profile': 'પ્રોફાઇલ',
        'settings': 'સેટિંગ્સ',
        'about_us': 'અમારા વિશે',
        'developer_page': 'ડેવલપર પેજ',
        'logout': 'લોગઆઉટ',
        'welcome_back': 'સ્વાગત છે',
        'create_account': 'એકાઉન્ટ બનાવો',
        'email': 'ઇમેઇલ એડ્રેસ',
        'password': 'પાસવર્ડ',
        'login': 'લોગિન',
        'signup': 'સાઇન અપ',
        'language': 'ભાષા',
        'verses': 'શ્લોકો',
        'translation': 'અનુવાદ',
        'commentary': 'ભાષ્ય',
        'my_profile': 'મારી પ્રોફાઇલ',
        'edit_profile': 'પ્રોફાઇલ ફેરફાર',
        'my_bookmarks': 'મારા બુકમાર્ક્સ',
        'reading_history': 'વાંચન ઇતિહાસ',
        'verses_read': 'વંચાયેલ શ્લોકો',
        'chapters_stat': 'અધ્યાય',
        'favorites_stat': 'મનપસંદ',
        'bookmark_added': 'શ્લોક સફળતાપૂર્વક બુકમાર્ક થયો',
        'bookmark_removed': 'બુકમાર્ક દૂર કરવામાં આવ્યો',
        'no_bookmarks': 'હજુ સુધી કોઈ બુકમાર્ક નથી',
        'no_history': 'હજુ સુધી કોઈ વાંચન ઇતિહાસ નથી',
        'save': 'સાચવો',
        'cancel': 'રદ કરો',
        'profile_updated': 'પ્રોફાઇલ સફળતાપૂર્વક અપડેટ થઈ',
        'ai_chatbot': 'AI ચેટબોટ',
        'listen': 'સાંભળો',
        'pause': 'થોભો',
        'next_verse': 'આગળનો શ્લોક',
        'previous_verse': 'અગાઉનો શ્લોક',
        'hindi': 'હિન્દી',
        'gujarati': 'ગુજરાતી',
        'resume_listening': 'સાંભળવાનું ફરી શરૂ કરો',
        'last_listened': 'તમે ત્યાં સુધી સાંભળ્યું હતું',
        'continue_listening_q': 'સાંભળવાનું ચાલુ રાખવું છે?',
        'resume_playback': 'ફરીથી પ્લે કરો',
        'unified_player_title': 'શ્રીમદ ભગવદ ગીતા પ્લેયર',
        'start_listening': 'બધા શ્લોકો સાંભળવાનું શરૂ કરો',
        'all_verses_range': 'અધ્યાય ૧ થી ૧૮ (૭૦૦ શ્લોકો)',
        'situations': 'પરિસ્થિતિ મુજબ માર્ગદર્શન',
        'stress': 'તણાવ',
        'confusion': 'મુંઝવણ',
        'fear': 'ડર',
        'anger': 'ક્રોધ',
        'motivation': 'પ્રેરણાનો અભાવ',
        'academic': 'અભ્યાસનું દબાણ',
        'career': 'કારકિર્દીની મુંઝવણ',
        'philosophical_guidance': 'દાર્શનિક માર્ગદર્શન:',
        'practical_advice': 'વ્યવહારુ સલાહ:',
        'got_it': 'સમજાયું',
      },
    };

    return translations[_currentLanguage]?[key] ?? key;
  }
}
