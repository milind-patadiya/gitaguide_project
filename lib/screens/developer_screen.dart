import 'package:flutter/material.dart';

import '../utils/json_uploader.dart';

class DeveloperScreen extends StatelessWidget {
  const DeveloperScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text("Developer Info", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.orange),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // App Logo
            Center(
              child: Image.asset(
                'assets/logo.png',
                height: 180,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.auto_stories, size: 100, color: Colors.orange),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "Gita Guide",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 30),

            // DATA UPLOAD SECTION (JSON)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  const Text(
                    "Admin Data Management",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.orange),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Select your Bhagavad Gita JSON file to upload all 700 verses to Firebase Firestore.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton.icon(
                    onPressed: () => JsonUploader.uploadJsonToFirestore(context),
                    icon: const Icon(Icons.upload_file),
                    label: const Text("Upload Verses JSON"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Developer Info Card
            _buildInfoCard(
              context,
              title: "Developed By",
              name: "Milind Patadiya",
              role: "Flutter Developer",
              icon: Icons.person,
            ),
            const SizedBox(height: 20),
            
            // Mentor Info Card
            _buildInfoCard(
              context,
              title: "Guided By",
              name: "Prof. Jigar Dave",
              role: "Project Mentor",
              icon: Icons.school,
            ),
            const SizedBox(height: 40),
            
            // University Info
            const Text(
              "Marwadi University",
              style: TextStyle(color: Colors.black87, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Image.asset(
              'assets/mulogo-removebg-preview.png',
              height: 70,
              errorBuilder: (context, error, stackTrace) => const Text("MU", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 40),
            
            const Text(
              "Version 1.0.0",
              style: TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, {required String title, required String name, required String role, required IconData icon}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(color: Colors.orange, fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Icon(icon, color: Colors.orange, size: 40),
          const SizedBox(height: 10),
          Text(name, style: const TextStyle(color: Colors.black87, fontSize: 22, fontWeight: FontWeight.bold)),
          Text(role, style: const TextStyle(color: Colors.black54, fontSize: 14)),
        ],
      ),
    );
  }
}
