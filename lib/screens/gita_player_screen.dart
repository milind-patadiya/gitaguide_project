import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../gita_data.dart';
import '../language_provider.dart';

class GitaPlayerScreen extends StatefulWidget {
  final int? initialChapter;
  final int? initialVerse;
  final bool autoStart;

  const GitaPlayerScreen({
    super.key,
    this.initialChapter,
    this.initialVerse,
    this.autoStart = false,
  });

  @override
  State<GitaPlayerScreen> createState() => _GitaPlayerScreenState();
}

class _GitaPlayerScreenState extends State<GitaPlayerScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  List<VerseData> _allVerses = [];
  int _currentIndex = 0;
  bool _isLoading = true;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _loadAllVerses();
    _audioPlayer.onPlayerComplete.listen((event) {
      _playNext();
    });
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });
  }

  Future<void> _loadAllVerses() async {
    final verses = await GitaData.getAllVerses();
    if (mounted) {
      setState(() {
        _allVerses = verses;
        if (widget.initialChapter != null && widget.initialVerse != null) {
          _currentIndex = _allVerses.indexWhere((v) =>
              v.chapterNumber == widget.initialChapter &&
              v.verseNumber == widget.initialVerse);
          if (_currentIndex == -1) _currentIndex = 0;
        }
        _isLoading = false;
      });
      if (widget.autoStart && _allVerses.isNotEmpty) {
        _playAudio();
      }
    }
  }

  Future<void> _playAudio() async {
    if (_allVerses.isEmpty) return;
    final verse = _allVerses[_currentIndex];
    
    try {
      // Fix: Use the calculated correctAudioPath to ensure sequential alignment
      // This ensures Ch 6 V 1 always plays the correct sequential audio file (verse_234.mp3)
      final path = verse.correctAudioPath;
      await _audioPlayer.play(AssetSource(path));
      _saveProgress();
    } catch (e) {
      debugPrint("Error playing audio: $e");
      // Fallback for asset-based audio if database has a manual override
      String? audioUrl = verse.audioUrl;
      if (audioUrl != null && audioUrl.isNotEmpty) {
        try {
          if (audioUrl.startsWith('http')) {
            await _audioPlayer.play(UrlSource(audioUrl));
          } else {
            String fullPath = audioUrl.startsWith("audio/") ? audioUrl : "audio/$audioUrl";
            await _audioPlayer.play(AssetSource(fullPath));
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

  void _playNext() {
    if (_currentIndex < _allVerses.length - 1) {
      setState(() {
        _currentIndex++;
      });
      _playAudio(); // Always play next if we were already playing or completed
      _saveProgress();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You have completed all verses!")),
      );
    }
  }

  void _playPrevious() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
      _playAudio();
      _saveProgress();
    }
  }

  Future<void> _saveProgress() async {
    if (_allVerses.isEmpty) return;
    final verse = _allVerses[_currentIndex];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_chapter', verse.chapterNumber);
    await prefs.setInt('last_verse', verse.verseNumber);
    
    if (mounted) {
      final lang = Provider.of<LanguageProvider>(context, listen: false);
      lang.addToReadingHistory(verse.chapterNumber, verse.verseNumber);
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);
    
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.orange)),
      );
    }

    if (_allVerses.isEmpty) {
      return const Scaffold(
        body: Center(child: Text("No verses found.")),
      );
    }

    final currentVerse = _allVerses[_currentIndex];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.orange),
        title: Text(
          lang.translate('app_title'),
          style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Chapter & Verse Header and Sanskrit Card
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
                          "Chapter-${currentVerse.chapterNumber} | Verse-${currentVerse.verseNumber}",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          currentVerse.shloka,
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
                          currentVerse.transliteration,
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
                  const SizedBox(height: 30),
                  
                  // Play/Pause Button
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: _isPlaying ? _pauseAudio : _playAudio,
                      icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, size: 30),
                      label: Text(
                        _isPlaying ? "PAUSE" : "PLAY TO LISTEN",
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(35),
                        ),
                        elevation: 5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Translations Section
                  _buildSectionTitle("English Translation"),
                  _buildContentText(currentVerse.translationEn),
                  const SizedBox(height: 20),

                  _buildSectionTitle("हिन्दी अनुवाद"),
                  _buildContentText(currentVerse.translationHi),
                  const SizedBox(height: 20),

                  _buildSectionTitle("ગુજરાતી અનુવાદ"),
                  _buildContentText(currentVerse.translationGu),
                  const SizedBox(height: 30),

                  // Commentary Section
                  _buildSectionTitle(lang.translate('commentary')),
                  _buildContentText(currentVerse.commentary),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),

          // Bottom Navigation Controls
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _currentIndex > 0 ? _playPrevious : null,
                    icon: const Icon(Icons.arrow_back),
                    label: Text(lang.translate('previous_verse')),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.orange,
                      side: const BorderSide(color: Colors.orange),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _currentIndex < _allVerses.length - 1 ? _playNext : null,
                    icon: const Icon(Icons.arrow_forward),
                    label: Text(lang.translate('next_verse')),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.orange,
                      side: const BorderSide(color: Colors.orange),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.orange,
      ),
    );
  }

  Widget _buildContentText(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Text(
        text.isEmpty ? "Not available" : text,
        style: const TextStyle(
          fontSize: 16,
          color: Colors.black87,
          height: 1.6,
        ),
      ),
    );
  }
}
