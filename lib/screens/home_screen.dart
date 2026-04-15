import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../gita_data.dart';
import '../language_provider.dart';
import '../widgets/chapter_card.dart';
import 'settings_screen.dart';
import 'auth_screen.dart';
import 'developer_screen.dart';
import 'about_us_screen.dart';
import 'profile_screen.dart';
import 'ai_chatbot_screen.dart';
import 'search_screen.dart';
import 'gita_player_screen.dart';
import 'chapter_details.dart';
import 'verse_details.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  int? lastChapter;
  int? lastVerse;
  VerseData? _verseOfTheDay;
  bool _isLoadingVotd = true;

  final List<Map<String, String>> chapters = [
    {"title": "Arjuna Visada Yoga", "description": "Arjuna's Dilemma"},
    {"title": "Sankhya Yoga", "description": "Transcendental Knowledge"},
    {"title": "Karma Yoga", "description": "Path of Action"},
    {"title": "Jnana Karma Sanyasa Yoga", "description": "Path of Knowledge"},
    {"title": "Karma Sanyasa Yoga", "description": "Path of Renunciation"},
    {"title": "Dhyana Yoga", "description": "Path of Meditation"},
    {"title": "Jnana Vijnana Yoga", "description": "Self-Knowledge"},
    {"title": "Aksara Brahma Yoga", "description": "Path of Imperishable Brahman"},
    {"title": "Raja Vidya Raja Guhya Yoga", "description": "The Most Confidential Knowledge"},
    {"title": "Vibhuti Yoga", "description": "Infinite Glories of God"},
    {"title": "Viswarupa Darshana Yoga", "description": "Vision of the Cosmic Form"},
    {"title": "Bhakti Yoga", "description": "Path of Devotion"},
    {"title": "Kshetra Kshetrajna Vibhaga Yoga", "description": "Individual and Ultimate Consciousness"},
    {"title": "Gunatraya Vibhaga Yoga", "description": "Three Gunas of Nature"},
    {"title": "Purushottama Yoga", "description": "Yoga of the Supreme Person"},
    {"title": "Daivasura Sampad Vibhaga Yoga", "description": "Divine and Demoniac Natures"},
    {"title": "Sraddhatraya Vibhaga Yoga", "description": "Three Divisions of Faith"},
    {"title": "Moksha Sanyasa Yoga", "description": "Final Liberation"},
  ];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await _loadLastRead();
    await _loadVerseOfTheDay();
  }

  Future<void> _loadVerseOfTheDay() async {
    setState(() => _isLoadingVotd = true);
    final allVerses = await GitaData.getAllVerses();
    if (allVerses.isNotEmpty) {
      // Pick a stable index based on the day of the year
      final now = DateTime.now();
      final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
      final index = dayOfYear % allVerses.length;
      if (mounted) {
        setState(() {
          _verseOfTheDay = allVerses[index];
          _isLoadingVotd = false;
        });
      }
    } else {
      if (mounted) setState(() => _isLoadingVotd = false);
    }
  }

  Future<void> _loadLastRead() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      lastChapter = prefs.getInt('last_chapter');
      lastVerse = prefs.getInt('last_verse');
    });
  }

  Widget _buildDashboard(LanguageProvider lang) {
    String formattedDate = DateFormat('MMMM dd, yyyy').format(DateTime.now());

    return RefreshIndicator(
      onRefresh: _loadInitialData,
      color: Colors.orange,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Greeting and Date
          Text(lang.translate('good_morning'), style: const TextStyle(fontSize: 18, color: Colors.black54)),
          Text(formattedDate, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.orange)),
          const SizedBox(height: 25),

          // Verse of the Day Card
          if (_verseOfTheDay != null)
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => VerseDetailsScreen(
                      chapterNumber: _verseOfTheDay!.chapterNumber,
                      verseNumber: _verseOfTheDay!.verseNumber,
                    ),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.orange.withValues(alpha: 0.1)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.auto_awesome, color: Colors.orange, size: 20),
                        SizedBox(width: 8),
                        Text(
                          "VERSE OF THE DAY",
                          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.orange, fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Text(
                      _verseOfTheDay!.shloka,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, height: 1.4),
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: Text(
                        "— Ch ${_verseOfTheDay!.chapterNumber}, Verse ${_verseOfTheDay!.verseNumber} —",
                        style: const TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 25),

          // Unified Player Box
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const GitaPlayerScreen(),
                ),
              ).then((_) => _loadLastRead());
            },
            child: Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange.shade300, Colors.orange.shade600],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -20,
                    top: -20,
                    child: Icon(Icons.play_circle_fill, size: 100, color: Colors.white.withValues(alpha: 0.2)),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          lang.translate('unified_player_title'),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          lang.translate('start_listening'),
                          style: const TextStyle(fontSize: 14, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 25),

          // Resume Listening Feature
          if (lastChapter != null)
            Container(
              padding: const EdgeInsets.all(20),
              margin: const EdgeInsets.only(bottom: 25),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.orange.withValues(alpha: 0.2)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        lang.translate('resume_listening'),
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange, fontSize: 16),
                      ),
                      const Icon(Icons.history, color: Colors.orange),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "${lang.translate('last_listened')} ${lang.translate('chapters')} $lastChapter – ${lang.translate('verses')} $lastVerse.",
                    style: const TextStyle(fontSize: 15, color: Colors.black87),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    lang.translate('continue_listening_q'),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => GitaPlayerScreen(
                            initialChapter: lastChapter,
                            initialVerse: lastVerse,
                            autoStart: true,
                          ),
                        ),
                      ).then((_) => _loadLastRead());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(lang.translate('resume_playback')),
                  ),
                ],
              ),
            ),

          // All Chapters Section
          Text(
            lang.translate('chapters'),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 15),
          
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: chapters.length,
            itemBuilder: (context, index) {
              final chapterNumber = index + 1;
              final chapter = chapters[index];
              return ChapterCard(
                number: chapterNumber,
                title: chapter["title"]!,
                description: chapter["description"]!,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChapterDetailsScreen(chapterNumber: chapterNumber),
                    ),
                  ).then((_) => _loadLastRead());
                },
              );
            },
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.orange),
        title: Text(lang.translate('app_title'), style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: ListView(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFFFFF3E0)),
              child: Column(
                children: [
                  Image.asset('assets/logo.png', height: 80, errorBuilder: (context, error, stackTrace) => const Icon(Icons.auto_stories, size: 50, color: Colors.orange)),
                  const SizedBox(height: 10),
                  Text(lang.translate('app_title'), style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            _drawerItem(Icons.person, lang.translate('profile'), () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
            }),
            _drawerItem(Icons.info, lang.translate('about_us'), () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const AboutUsScreen()));
            }),
            _drawerItem(Icons.code, lang.translate('developer_page'), () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const DeveloperScreen()));
            }),
            _drawerItem(Icons.settings, lang.translate('settings'), () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
            }),
            const Divider(),
            _drawerItem(Icons.logout, lang.translate('logout'), () async {
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              final navigator = Navigator.of(context);
              try {
                await FirebaseAuth.instance.signOut();
                navigator.pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const AuthScreen()),
                  (route) => false,
                );
              } catch (e) {
                scaffoldMessenger.showSnackBar(
                  SnackBar(content: Text("Logout failed: $e")),
                );
              }
            }),
          ],
        ),
      ),
      body: [
        _buildDashboard(lang),
        const AIChatbotScreen(),
        const SearchScreen(),
        const ProfileScreen(),
      ][_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.black45,
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home), label: lang.translate('home')),
          BottomNavigationBarItem(icon: const Icon(Icons.chat_bubble_outline), label: lang.translate('ai_chatbot')),
          BottomNavigationBarItem(icon: const Icon(Icons.search), label: lang.translate('search')),
          BottomNavigationBarItem(icon: const Icon(Icons.person), label: lang.translate('profile')),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.orange),
      title: Text(title, style: const TextStyle(color: Colors.black87)),
      onTap: onTap,
    );
  }
}
