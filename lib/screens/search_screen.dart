import 'package:flutter/material.dart';
import 'verse_details.dart';
import '../gita_data.dart';
import '../language_provider.dart';
import 'package:provider/provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;

  // Real search function utilizing the hybrid GitaData service
  Future<void> _performSearch(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    // Fetch all verses (cached in GitaData)
    final allVerses = await GitaData.getAllVerses();
    final lowerQuery = query.toLowerCase();

    final results = allVerses.where((verse) {
      // 1. Check chapter/verse numbers
      if (verse.chapterNumber.toString() == query || verse.verseNumber.toString() == query) return true;
      if ("${verse.chapterNumber}.${verse.verseNumber}" == query) return true;

      // 2. Check shloka text
      if (verse.shloka.toLowerCase().contains(lowerQuery)) return true;

      // 3. Check transliteration
      if (verse.transliteration.toLowerCase().contains(lowerQuery)) return true;

      // 4. Check translations (Search all languages for maximum reach)
      if (verse.translationEn.toLowerCase().contains(lowerQuery)) return true;
      if (verse.translationHi.toLowerCase().contains(lowerQuery)) return true;
      if (verse.translationGu.toLowerCase().contains(lowerQuery)) return true;

      return false;
    }).toList();

    if (mounted) {
      setState(() {
        _searchResults = results.map((v) => {
          "chapter": v.chapterNumber,
          "verse": v.verseNumber,
          "text": v.shloka,
          "data": v // Keep a reference to the whole object
        }).toList();
        _isSearching = false;
      });
    }
  }

  String _getSnippet(VerseData data, String language) {
    if (language == 'Hindi') return data.translationHi;
    if (language == 'Gujarati') return data.translationGu;
    return data.translationEn;
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(lang.translate('search'), style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _performSearch,
              decoration: InputDecoration(
                hintText: "Search by keyword or verse number...",
                prefixIcon: const Icon(Icons.search, color: Colors.orange),
                suffixIcon: _isSearching 
                    ? const Padding(padding: EdgeInsets.all(10), child: CircularProgressIndicator(strokeWidth: 2, color: Colors.orange))
                    : null,
                filled: true,
                fillColor: const Color(0xFFFFF3E0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: _searchResults.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_searchController.text.isEmpty ? Icons.auto_stories : Icons.search_off, size: 80, color: Colors.grey[200]),
                        const SizedBox(height: 10),
                        Text(
                          _searchController.text.isEmpty 
                              ? "Start typing to search 700 verses" 
                              : "No results found for \"${_searchController.text}\"", 
                          style: const TextStyle(color: Colors.grey)
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _searchResults.length,
                    itemBuilder: (context, index) {
                      final result = _searchResults[index];
                      final VerseData verse = result['data'];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                          side: BorderSide(color: Colors.orange.withValues(alpha: 0.1)),
                        ),
                        color: const Color(0xFFFFF7ED),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          title: Text(
                            "Chapter ${result['chapter']}, Verse ${result['verse']}",
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 5),
                              Text(
                                result['text'], 
                                style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.black87),
                                maxLines: 1, 
                                overflow: TextOverflow.ellipsis
                              ),
                              const SizedBox(height: 5),
                              Text(
                                _getSnippet(verse, lang.currentLanguage), 
                                maxLines: 2, 
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13, color: Colors.black54),
                              ),
                            ],
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.orange),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => VerseDetailsScreen(
                                  chapterNumber: result['chapter'],
                                  verseNumber: result['verse'],
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
