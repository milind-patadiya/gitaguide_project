import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../language_provider.dart';
import 'verse_details.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);
    final history = lang.readingHistory;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.orange),
        title: Text(
          lang.translate('reading_history'),
          style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
        ),
      ),
      body: history.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.orange.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  Text(
                    lang.translate('no_history'),
                    style: const TextStyle(color: Colors.black54, fontSize: 18),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: history.length,
              itemBuilder: (context, index) {
                final parts = history[index].split('.');
                final chapter = int.parse(parts[0]);
                final verse = int.parse(parts[1]);

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFFFF3E0),
                      child: Icon(Icons.menu_book, color: Colors.orange, size: 20),
                    ),
                    title: Text(
                      "${lang.translate('verses')} $chapter.$verse",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text("Viewed recently"),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.orange),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => VerseDetailsScreen(
                            chapterNumber: chapter,
                            verseNumber: verse,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
