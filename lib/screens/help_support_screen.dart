import 'package:flutter/material.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.orange),
        title: const Text("Help & Support", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            "Frequently Asked Questions",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.orange),
          ),
          const SizedBox(height: 20),
          _buildFAQItem(
            "How do I change the language?",
            "You can change the language in the Settings screen by selecting your preferred language chip.",
          ),
          _buildFAQItem(
            "Can I use the app offline?",
            "The app requires an internet connection to fetch verses from the database initially. Once loaded, they are cached for better performance.",
          ),
          _buildFAQItem(
            "How does the AI Chatbot work?",
            "The chatbot uses Google Gemini AI to provide spiritual guidance based on the teachings of the Bhagavad Gita.",
          ),
          const SizedBox(height: 30),
          const Text(
            "Contact Us",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.orange),
          ),
          const SizedBox(height: 15),
          const Card(
            color: Color(0xFFFFF3E0),
            child: Padding(
              padding: EdgeInsets.all(15),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.email, color: Colors.orange),
                    title: Text("Email Support"),
                    subtitle: Text("support@gitaguide.com"),
                  ),
                  ListTile(
                    leading: Icon(Icons.web, color: Colors.orange),
                    title: Text("Website"),
                    subtitle: Text("www.gitaguide.com"),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return ExpansionTile(
      title: Text(question, style: const TextStyle(fontWeight: FontWeight.bold)),
      iconColor: Colors.orange,
      children: [
        Padding(
          padding: const EdgeInsets.all(15.0),
          child: Text(answer, style: const TextStyle(color: Colors.black87, height: 1.5)),
        ),
      ],
    );
  }
}
