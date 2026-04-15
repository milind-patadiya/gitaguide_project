import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

class JsonUploader {
  static Future<void> uploadJsonToFirestore(BuildContext context) async {
    try {
      // 1. Pick the JSON file
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result == null) return;

      String content;
      if (kIsWeb) {
        final bytes = result.files.single.bytes;
        if (bytes == null) return;
        content = utf8.decode(bytes);
      } else {
        File file = File(result.files.single.path!);
        content = await file.readAsString();
      }

      List<dynamic> verses = json.decode(content);

      if (verses.isEmpty) {
        if (context.mounted) _showSnackBar(context, "JSON file is empty.");
        return;
      }

      // 2. Upload in batches to Firestore AND dual-write to Realtime Database
      final FirebaseFirestore firestore = FirebaseFirestore.instance;
      final DatabaseReference rtdbRef = FirebaseDatabase.instance.ref('verses');
      
      WriteBatch firestoreBatch = firestore.batch();
      int count = 0;
      int totalCount = 0;

      for (var verse in verses) {
        Map<String, dynamic> data = Map<String, dynamic>.from(verse);
        
        final chapter = data['chapterNumber'];
        final verseNum = data['verseNumber'];
        
        if (chapter == null || verseNum == null) continue;

        // Ensure proper types for numbers
        final int cNum = int.tryParse(chapter.toString()) ?? chapter;
        final int vNum = int.tryParse(verseNum.toString()) ?? verseNum;
        data['chapterNumber'] = cNum;
        data['verseNumber'] = vNum;

        final String documentId = "${cNum}_$vNum";

        // A. Firestore Batch
        DocumentReference ref = firestore.collection('verses').doc(documentId);
        firestoreBatch.set(ref, data);
        
        // B. Realtime Database Write
        // (RTDB doesn't have a direct batch like Firestore, but we can fire them off)
        rtdbRef.child(documentId).set(data);
        
        count++;
        totalCount++;

        // Firestore batch limit is 500
        if (count == 500) {
          await firestoreBatch.commit();
          firestoreBatch = firestore.batch();
          count = 0;
        }
      }

      if (count > 0) {
        await firestoreBatch.commit();
      }

      if (context.mounted) {
        _showSnackBar(context, "Successfully synced $totalCount verses to BOTH Firestore and Realtime Database.");
      }
    } catch (e) {
      debugPrint("JSON Upload Error: $e");
      if (context.mounted) {
        _showSnackBar(context, "Error uploading JSON: $e");
      }
    }
  }

  static void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
