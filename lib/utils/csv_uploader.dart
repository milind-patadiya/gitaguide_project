import 'dart:convert';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

class CsvUploader {
  static Future<void> uploadCsvToRealtimeDatabase(BuildContext context) async {
    try {
      // 1. Pick the CSV file
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result == null) return;

      List<List<dynamic>> fields;
      if (kIsWeb) {
        final bytes = result.files.single.bytes;
        if (bytes == null) return;
        final content = utf8.decode(bytes);
        fields = const CsvToListConverter().convert(content);
      } else {
        final path = result.files.single.path;
        if (path == null) return;
        File file = File(path);
        final input = file.openRead();
        fields = await input
            .transform(utf8.decoder)
            .transform(const CsvToListConverter())
            .toList();
      }

      if (fields.isEmpty) {
        if (context.mounted) _showSnackBar(context, "CSV file is empty.");
        return;
      }

      // 2. Parse headers
      final List<String> headers = fields[0].map((e) => e.toString().trim()).toList();

      // 3. Dual Upload (RTDB + Firestore)
      const String databaseUrl = 'https://gitaguide-10c6b-default-rtdb.asia-southeast1.firebasedatabase.app';
      final DatabaseReference dbRef = FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: databaseUrl,
      ).ref('verses');
      
      final FirebaseFirestore firestore = FirebaseFirestore.instance;
      WriteBatch firestoreBatch = firestore.batch();
      
      int totalCount = 0;
      int batchCount = 0;

      for (int i = 1; i < fields.length; i++) {
        final row = fields[i];
        if (row.length < headers.length) continue;

        Map<String, dynamic> data = {};
        for (int j = 0; j < headers.length; j++) {
          var value = row[j];
          // Handle numeric values
          if (headers[j] == 'chapterNumber' || headers[j] == 'verseNumber') {
            value = int.tryParse(value.toString()) ?? value;
          }
          data[headers[j]] = value;
        }

        final chapter = data['chapterNumber'];
        final verse = data['verseNumber'];
        
        if (chapter == null || verse == null) continue;

        // Dual Write Key
        final String docId = "${chapter}_$verse";

        // A. Realtime Database
        await dbRef.child(docId).set(data);
        
        // B. Firestore Batch
        firestoreBatch.set(firestore.collection('verses').doc(docId), data);
        
        totalCount++;
        batchCount++;

        // Commit Firestore batch every 500 records
        if (batchCount == 500) {
          await firestoreBatch.commit();
          firestoreBatch = firestore.batch();
          batchCount = 0;
        }
      }

      // Final commit for remaining Firestore records
      if (batchCount > 0) {
        await firestoreBatch.commit();
      }

      if (context.mounted) {
        _showSnackBar(context, "Successfully synced $totalCount verses to BOTH Realtime Database and Firestore.");
      }
    } catch (e) {
      debugPrint("CSV Upload Error: $e");
      if (context.mounted) {
        _showSnackBar(context, "Error uploading CSV: $e");
      }
    }
  }

  static void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
