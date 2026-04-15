import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../language_provider.dart';

class SituationsScreen extends StatelessWidget {
  const SituationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);

    final List<Map<String, dynamic>> situations = [
      {
        "title": lang.translate('stress'),
        "icon": Icons.psychology,
        "color": Colors.blue,
        "guidance": "Focus on your actions, not the outcomes. Stress often comes from worrying about things we cannot control. Bhagavad Gita teaches us to perform our duty with full dedication and leave the rest to the universe.",
        "advice": "Practice mindfulness and focus on the 'now'. Dedicate your work to a higher purpose to reduce the burden of personal expectation."
      },
      {
        "title": lang.translate('confusion'),
        "icon": Icons.help_outline,
        "color": Colors.purple,
        "guidance": "In moments of indecision, look inward. Confusion arises when our values are not aligned with our actions. Krishna advises Arjuna to follow his 'Dharma'—his inherent nature and duty.",
        "advice": "Take a step back, meditate for clarity, and choose the path that aligns with your core values and long-term well-being."
      },
      {
        "title": lang.translate('fear'),
        "icon": Icons.warning_amber_rounded,
        "color": Colors.redAccent,
        "guidance": "Fear is an illusion of the mind. The soul is eternal and cannot be harmed. Understanding that change is the law of the universe helps in overcoming the fear of loss.",
        "advice": "Identify what you are truly afraid of. Is it something real or just a thought? Courage is not the absence of fear, but the realization that something else is more important."
      },
      {
        "title": lang.translate('anger'),
        "icon": Icons.whatshot,
        "color": Colors.deepOrange,
        "guidance": "Anger clouds judgment and leads to self-destruction. It usually stems from unfulfilled desires. Controlling your senses and expectations is the key to managing anger.",
        "advice": "Pause before you react. Take deep breaths. Try to understand the root desire that was frustrated, and practice detachment from that specific outcome."
      },
      {
        "title": lang.translate('motivation'),
        "icon": Icons.battery_alert,
        "color": Colors.teal,
        "guidance": "Motivation should come from within, not from external rewards. Work done with a sense of duty and contribution is more sustainable than work done for personal gain.",
        "advice": "Connect your daily tasks to a larger goal or service. Small, consistent actions are better than waiting for a big burst of inspiration."
      },
      {
        "title": lang.translate('academic'),
        "icon": Icons.school,
        "color": Colors.indigo,
        "guidance": "Knowledge is a tool for growth, not just for grades. Treat your studies as a form of worship or 'Yajna'. Do your best without being paralyzed by the fear of failure.",
        "advice": "Break your goals into manageable chunks. Remember that your worth is not defined by a single exam or grade."
      },
      {
        "title": lang.translate('career'),
        "icon": Icons.work,
        "color": Colors.brown,
        "guidance": "It is better to follow your own path, even if imperfectly, than to follow someone else's path perfectly. Success is finding a career that matches your 'Swadharma' (own nature).",
        "advice": "List your strengths and interests. Seek a path that allows you to use your natural talents to contribute to society."
      },
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.orange),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          lang.translate('situations'),
          style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
        ),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          childAspectRatio: 1.1,
        ),
        itemCount: situations.length,
        itemBuilder: (context, index) {
          final situation = situations[index];
          return InkWell(
            onTap: () => _showGuidanceDialog(context, situation, lang),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              decoration: BoxDecoration(
                color: situation['color'].withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: situation['color'].withOpacity(0.3)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(situation['icon'], size: 40, color: situation['color']),
                  const SizedBox(height: 10),
                  Text(
                    situation['title'],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: situation['color'].withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showGuidanceDialog(BuildContext context, Map<String, dynamic> situation, LanguageProvider lang) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(situation['icon'], color: situation['color']),
            const SizedBox(width: 10),
            Flexible(child: Text(situation['title'])),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                lang.translate('philosophical_guidance'),
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
              ),
              const SizedBox(height: 8),
              Text(situation['guidance'], style: const TextStyle(fontSize: 16, height: 1.4)),
              const SizedBox(height: 20),
              Text(
                lang.translate('practical_advice'),
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
              ),
              const SizedBox(height: 8),
              Text(situation['advice'], style: const TextStyle(fontSize: 16, height: 1.4, fontStyle: FontStyle.italic)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(lang.translate('got_it'), style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
