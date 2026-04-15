import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:audioplayers/audioplayers.dart';
import '../language_provider.dart';
import '../gita_data.dart';

class VerseDetailsScreen extends StatefulWidget {
  final int chapterNumber;
  final int verseNumber;
  final bool autoPlay;

  const VerseDetailsScreen({
    super.key,
    required this.chapterNumber,
    required this.verseNumber,
    this.autoPlay = false,
  });

  @override
  State<VerseDetailsScreen> createState() => _VerseDetailsScreenState();
}

class _VerseDetailsScreenState extends State<VerseDetailsScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  VerseData? _verseData;
  bool _isLoading = true;
  bool _isPlaying = false;
  late int _currentVerse;
  late int _currentChapter;

  final List<int> _chapterMaxVerses = [
    47, 72, 43, 42, 29, 47, 30, 28, 34, 42, 55, 20, 35, 27, 20, 24, 28, 78
  ];

  @override
  void initState() {
    super.initState();
    _currentChapter = widget.chapterNumber;
    _currentVerse = widget.verseNumber;
    _loadVerseData();
    
    _audioPlayer.onPlayerComplete.listen((event) {
      _handlePlaybackComplete();
    });
    
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });
  }

  Future<void> _loadVerseData() async {
    setState(() => _isLoading = true);
    final data = await GitaData.getVerse(_currentChapter, _currentVerse);
    if (mounted) {
      setState(() {
        _verseData = data;
        _isLoading = false;
      });
      _saveLastRead();
      if (widget.autoPlay && data != null) {
        _playAudio();
      }
    }
  }

  Future<void> _saveLastRead() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_chapter', _currentChapter);
    await prefs.setInt('last_verse', _currentVerse);
    if (mounted) {
      final lang = Provider.of<LanguageProvider>(context, listen: false);
      lang.addToReadingHistory(_currentChapter, _currentVerse);
    }
  }

  void _handlePlaybackComplete() {
    setState(() => _isPlaying = false);
    _navigateToNextVerse();
  }

  Future<void> _navigateToNextVerse() async {
    if (_currentVerse < _chapterMaxVerses[_currentChapter - 1]) {
      setState(() {
        _currentVerse++;
      });
      _loadVerseData();
    } else if (_currentChapter < 18) {
      setState(() {
        _currentChapter++;
        _currentVerse = 1;
      });
      _loadVerseData();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You have completed the Bhagavad Gita!")),
      );
    }
  }

  Future<void> _navigateToPreviousVerse() async {
    if (_currentVerse > 1) {
      setState(() {
        _currentVerse--;
      });
      _loadVerseData();
    } else if (_currentChapter > 1) {
      setState(() {
        _currentChapter--;
        _currentVerse = _chapterMaxVerses[_currentChapter - 1];
      });
      _loadVerseData();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("This is the first verse!")),
      );
    }
  }

  Future<void> _playAudio() async {
    if (_verseData == null) return;
    
    try {
      // Fix: Use the calculated correctAudioPath to ensure sequential alignment
      // This bypasses any incorrect mapping in the database
      final path = _verseData!.correctAudioPath;
      await _audioPlayer.play(AssetSource(path));
    } catch (e) {
      debugPrint("Error playing audio: $e");
      // Fallback to database URL if asset fails
      if (_verseData!.audioUrl != null && _verseData!.audioUrl!.isNotEmpty) {
        try {
          if (_verseData!.audioUrl!.startsWith('http')) {
             await _audioPlayer.play(UrlSource(_verseData!.audioUrl!));
          } else {
             await _audioPlayer.play(AssetSource(_verseData!.audioUrl!));
          }
        } catch (e2) {
          debugPrint("Fallback audio error: $e2");
        }
      }
    }
  }

  Future<void> _pauseAudio() async {
    await _audioPlayer.pause();
  }

  void _shareVerse(String shloka, String translation) {
    final text = "Gita Guide - Verse $_currentChapter.$_currentVerse\n\n$shloka\n\nTranslation:\n$translation";
    Share.shareUri(Uri.parse(text));
  }

  String _getDisplayTranslation(VerseData data, String language) {
    if (language == 'Hindi') return data.translationHi;
    if (language == 'Gujarati') return data.translationGu;
    return data.translationEn;
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);
    final isBookmarked = lang.isVerseBookmarked(_currentChapter, _currentVerse);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.orange),
        title: Text(
          "${lang.translate('verses')} $_currentChapter.$_currentVerse",
          style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share), 
            onPressed: () => _verseData != null ? _shareVerse(_verseData!.shloka, _getDisplayTranslation(_verseData!, lang.currentLanguage)) : null,
          ),
          IconButton(
            icon: Icon(isBookmarked ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () {
              lang.toggleBookmark(_currentChapter, _currentVerse);
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.orange))
          : _verseData == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 60, color: Colors.orange),
                      const SizedBox(height: 15),
                      const Text("We couldn't load this verse."),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _loadVerseData, 
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
                        child: const Text("Retry Connection"),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Shloka Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF3E0),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.orange.withValues(alpha: 0.2)),
                        ),
                        child: Column(
                          children: [
                            Text(
                              _verseData!.shloka,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Divider(color: Colors.orange, indent: 50, endIndent: 50),
                            const SizedBox(height: 20),
                            Text(
                              _verseData!.transliteration,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontStyle: FontStyle.italic,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      // Audio Controls
                      Center(
                        child: ElevatedButton.icon(
                          onPressed: _isPlaying ? _pauseAudio : _playAudio,
                          icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                          label: Text(lang.translate(_isPlaying ? 'pause' : 'listen')),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      
                      // All Translations
                      _buildTranslationSection("English Translation", _verseData!.translationEn),
                      const SizedBox(height: 20),
                      _buildTranslationSection("हिन्दी अनुवाद", _verseData!.translationHi),
                      const SizedBox(height: 20),
                      _buildTranslationSection("ગુજરાતી અનુવાદ", _verseData!.translationGu),
                      const SizedBox(height: 30),
                      
                      // Commentary Section
                      Text(
                        lang.translate('commentary'),
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.orange),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _verseData!.commentary,
                        style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
                      ),
                      const SizedBox(height: 40),
                      
                      // Navigation Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _navigateToPreviousVerse,
                              icon: const Icon(Icons.arrow_back, color: Colors.orange),
                              label: Text(lang.translate('previous_verse'), style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.orange),
                                padding: const EdgeInsets.symmetric(vertical: 15),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _navigateToNextVerse,
                              icon: const Icon(Icons.arrow_forward, color: Colors.orange),
                              label: Text(lang.translate('next_verse'), style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.orange),
                                padding: const EdgeInsets.symmetric(vertical: 15),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
    );
  }

  Widget _buildTranslationSection(String title, String translation) {
    if (translation.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange),
        ),
        const SizedBox(height: 8),
        Text(
          translation,
          style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.6),
        ),
      ],
    );
  }
}
