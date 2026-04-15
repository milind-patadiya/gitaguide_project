import 'package:flutter/material.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.orange),
        title: const Text("About Gita Guide", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.asset(
                'assets/logo.png',
                height: 150,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.auto_stories, size: 100, color: Colors.orange),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Our Mission",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.orange),
            ),
            const SizedBox(height: 10),
            const Text(
              "Gita Guide is dedicated to bringing the timeless wisdom of the Bhagavad Gita to the modern world in a simple, accessible, and elegant format. Our goal is to provide a spiritual companion that helps you find peace and guidance in your daily life.",
              style: TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
            ),
            const SizedBox(height: 30),
            const Text(
              "What we offer",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.orange),
            ),
            const SizedBox(height: 10),
            _buildFeatureItem(Icons.menu_book, "Complete 700 verses with translations."),
            _buildFeatureItem(Icons.history, "Last read tracking to never lose your place."),
            _buildFeatureItem(Icons.language, "Multiple language support for global reach."),
            _buildFeatureItem(Icons.bookmark, "Save your favorite shlokas for quick access."),
            const SizedBox(height: 30),
            const Text(
              "Academic Project",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.orange),
            ),
            const SizedBox(height: 10),
            const Text(
              "This application was developed as a final year project at Marwadi University. It represents a fusion of ancient spiritual heritage and modern technology.",
              style: TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
            ),
            const SizedBox(height: 40),
            const Center(
              child: Text(
                "© 2024 Gita Guide. All rights reserved.",
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.orange, size: 24),
          const SizedBox(width: 15),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 16, color: Colors.black87))),
        ],
      ),
    );
  }
}
