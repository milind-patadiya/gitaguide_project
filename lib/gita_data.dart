import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class VerseData {
  final int chapterNumber;
  final int verseNumber;
  final String shloka;
  final String translationEn;
  final String translationHi;
  final String translationGu;
  final String transliteration;
  final String commentary;
  final String? audioUrl;

  VerseData({
    required this.chapterNumber,
    required this.verseNumber,
    required this.shloka,
    required this.translationEn,
    required this.translationHi,
    required this.translationGu,
    required this.transliteration,
    required this.commentary,
    this.audioUrl,
  });

  factory VerseData.fromMap(Map<dynamic, dynamic> data) {
    return VerseData(
      chapterNumber: _toInt(data['chapterNumber']),
      verseNumber: _toInt(data['verseNumber']),
      shloka: data['shloka']?.toString() ?? '',
      translationEn: (data['translation_en'] ?? data['translationEn'] ?? '').toString(),
      translationHi: (data['translation_hi'] ?? data['translationHi'] ?? '').toString(),
      translationGu: (data['translation_gu'] ?? data['translationGu'] ?? '').toString(),
      transliteration: (data['transliteration'] ?? '').toString(),
      commentary: (data['commentary'] ?? '').toString(),
      audioUrl: data['audioUrl']?.toString(),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is num) return value.toInt();
    return 0;
  }

  String get correctAudioPath {
    const List<int> chapterMaxVerses = [
      47, 72, 43, 42, 29, 47, 30, 28, 34, 42, 55, 20, 35, 27, 20, 24, 28, 78
    ];

    int absoluteIndex = 0;
    for (int i = 0; i < chapterNumber - 1; i++) {
      absoluteIndex += chapterMaxVerses[i];
    }
    absoluteIndex += verseNumber;
    return "audio/verse_$absoluteIndex.mp3";
  }
}

class GitaData {
  static List<VerseData>? _cachedVerses;

  /// Optimized internal getter for the primary database reference
  static DatabaseReference get _dbRef {
    // Relying on default instance which uses firebase_options.dart
    // This is more stable on most mobile platforms than manual instanceFor
    return FirebaseDatabase.instance.ref();
  }

  /// THE HYBRID VERSES LOADER
  /// Attempts RTDB first, falls back to Firestore for maximum reliability.
  static Future<List<VerseData>> getAllVerses() async {
    if (_cachedVerses != null && _cachedVerses!.isNotEmpty) {
      return _cachedVerses!;
    }

    debugPrint("GitaData: Starting data fetch (Hybrid Model)...");

    // 1. Attempt Realtime Database (RTDB)
    try {
      final snapshot = await _dbRef.child('verses').get().timeout(const Duration(seconds: 10));
      if (snapshot.exists && snapshot.value != null) {
        final List<VerseData> verses = _parseData(snapshot.value);
        if (verses.isNotEmpty) {
          debugPrint("GitaData: Data source -> Realtime Database (${verses.length} verses)");
          _cachedVerses = verses;
          return verses;
        }
      }
    } catch (e) {
      debugPrint("GitaData: RTDB Fetch Error/Timeout: $e");
    }

    // 2. Fallback to Cloud Firestore
    debugPrint("GitaData: RTDB failed or empty, falling back to Firestore...");
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('verses')
          .get()
          .timeout(const Duration(seconds: 10));

      if (querySnapshot.docs.isNotEmpty) {
        final List<VerseData> verses = querySnapshot.docs.map((doc) {
          return VerseData.fromMap(doc.data());
        }).toList();

        _sortVerses(verses);
        debugPrint("GitaData: Data source -> Firestore fallback (${verses.length} verses)");
        _cachedVerses = verses;
        return verses;
      }
    } catch (e) {
      debugPrint("GitaData: Firestore Fallback Error/Timeout: $e");
    }

    debugPrint("GitaData WARNING: No data found in either RTDB or Firestore.");
    return [];
  }

  /// Dedicated parser for complex RTDB structures
  static List<VerseData> _parseData(dynamic data) {
    final List<VerseData> verses = [];
    if (data is Map) {
      data.forEach((key, value) {
        if (value is Map) {
          if (value.containsKey('shloka') || value.containsKey('verseNumber')) {
            verses.add(VerseData.fromMap(value));
          } else {
            // Check deeper if structure is nested
            value.forEach((vKey, vValue) {
              if (vValue is Map && (vValue.containsKey('shloka') || vValue.containsKey('verseNumber'))) {
                verses.add(VerseData.fromMap(vValue));
              }
            });
          }
        } else if (value is List) {
          for (var item in value) {
            if (item is Map) verses.add(VerseData.fromMap(item));
          }
        }
      });
    } else if (data is List) {
      for (var item in data) {
        if (item is Map) verses.add(VerseData.fromMap(item));
      }
    }
    _sortVerses(verses);
    return verses;
  }

  static void _sortVerses(List<VerseData> verses) {
    verses.sort((a, b) {
      if (a.chapterNumber != b.chapterNumber) {
        return a.chapterNumber.compareTo(b.chapterNumber);
      }
      return a.verseNumber.compareTo(b.verseNumber);
    });
  }

  static Future<List<VerseData>> getVersesByChapter(int chapter) async {
    final all = await getAllVerses();
    return all.where((v) => v.chapterNumber == chapter).toList();
  }

  static Future<VerseData?> getVerse(int chapter, int verse) async {
    final all = await getAllVerses();
    try {
      return all.firstWhere((v) => v.chapterNumber == chapter && v.verseNumber == verse);
    } catch (e) {
      return null;
    }
  }
}
