import 'package:flutter/material.dart';
import '../gita_data.dart';
import 'verse_details.dart';

class ChapterDetailsScreen extends StatefulWidget {
  final int chapterNumber;

  const ChapterDetailsScreen({super.key, required this.chapterNumber});

  @override
  State<ChapterDetailsScreen> createState() => _ChapterDetailsScreenState();
}

class _ChapterDetailsScreenState extends State<ChapterDetailsScreen> {
  bool _isLoading = true;
  List<VerseData> _verses = [];

  final List<Map<String, dynamic>> _chapters = [
    {"title": "Arjuna Visada Yoga", "verses": 47, "summary": "Arjuna's Dilemma - Arjuna's despair on the battlefield."},
    {"title": "Sankhya Yoga", "verses": 72, "summary": "Transcendental Knowledge - Krishna's first teachings to Arjuna."},
    {"title": "Karma Yoga", "verses": 43, "summary": "Path of Action - Performing one's duty without attachment."},
    {"title": "Jnana Karma Sanyasa Yoga", "verses": 42, "summary": "Path of Knowledge and Discipline of Action."},
    {"title": "Karma Sanyasa Yoga", "verses": 29, "summary": "Path of Renunciation."},
    {"title": "Dhyana Yoga", "verses": 47, "summary": "Path of Meditation."},
    {"title": "Jnana Vijnana Yoga", "verses": 30, "summary": "Self-Knowledge and Enlightenment."},
    {"title": "Aksara Brahma Yoga", "verses": 28, "summary": "Path of the Imperishable Brahman."},
    {"title": "Raja Vidya Raja Guhya Yoga", "verses": 34, "summary": "The Most Confidential Knowledge."},
    {"title": "Vibhuti Yoga", "verses": 42, "summary": "The Infinite Glories of God."},
    {"title": "Viswarupa Darshana Yoga", "verses": 55, "summary": "The Vision of the Cosmic Form."},
    {"title": "Bhakti Yoga", "verses": 20, "summary": "Path of Devotion."},
    {"title": "Kshetra Kshetrajna Vibhaga Yoga", "verses": 35, "summary": "The Individual and Ultimate Consciousness."},
    {"title": "Gunatraya Vibhaga Yoga", "verses": 27, "summary": "The Three Guna (Modes of Nature)."},
    {"title": "Purushottama Yoga", "verses": 20, "summary": "The Yoga of the Supreme Divine Person."},
    {"title": "Daivasura Sampad Vibhaga Yoga", "verses": 24, "summary": "The Divine and the Demoniac Natures."},
    {"title": "Sraddhatraya Vibhaga Yoga", "verses": 28, "summary": "The Three Divisions of Faith."},
    {"title": "Moksha Sanyasa Yoga", "verses": 78, "summary": "Final Liberation through Renunciation."},
  ];

  @override
  void initState() {
    super.initState();
    _loadChapterVerses();
  }

  Future<void> _loadChapterVerses() async {
    setState(() => _isLoading = true);
    final verses = await GitaData.getVersesByChapter(widget.chapterNumber);
    if (mounted) {
      setState(() {
        _verses = verses;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final chapter = _chapters[widget.chapterNumber - 1];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.orange),
        title: Text(
          "Chapter ${widget.chapterNumber}",
          style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Colors.orange))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  chapter["title"] as String,
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.list_alt, color: Colors.orange, size: 20),
                    const SizedBox(width: 5),
                    Text("${chapter["verses"]} Verses", style: const TextStyle(color: Colors.black54, fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 25),
                const Text(
                  "Chapter Summary",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.orange),
                ),
                const SizedBox(height: 10),
                Text(
                  chapter["summary"] as String,
                  style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
                ),
                const SizedBox(height: 30),
                const Text(
                  "Verses",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.orange),
                ),
                const SizedBox(height: 15),
                
                if (_verses.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Column(
                        children: [
                          const Icon(Icons.cloud_off, size: 60, color: Colors.grey),
                          const SizedBox(height: 15),
                          const Text(
                            "Unable to load verses.",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black54),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            "Please check your internet connection.",
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 25),
                          ElevatedButton.icon(
                            onPressed: _loadChapterVerses,
                            icon: const Icon(Icons.refresh),
                            label: const Text("Retry Fetching"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _verses.length,
                    itemBuilder: (context, index) {
                      final verse = _verses[index];

                      return Card(
                        color: const Color(0xFFFFF3E0),
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.orange,
                            child: Text("${verse.verseNumber}", style: const TextStyle(color: Colors.white)),
                          ),
                          title: Text(
                            "Verse ${verse.chapterNumber}.${verse.verseNumber}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            verse.shloka,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: const Icon(Icons.play_circle_fill, color: Colors.orange),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => VerseDetailsScreen(
                                  chapterNumber: verse.chapterNumber,
                                  verseNumber: verse.verseNumber,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
    );
  }
}
