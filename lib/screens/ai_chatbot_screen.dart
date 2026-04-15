import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../language_provider.dart';

class AIChatbotScreen extends StatefulWidget {
  const AIChatbotScreen({super.key});

  @override
  State<AIChatbotScreen> createState() => _AIChatbotScreenState();
}

class _AIChatbotScreenState extends State<AIChatbotScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, String>> _displayMessages = [];
  bool _isLoading = false;

  // The API Key is now exclusively loaded from the .env file for security.
  // Ensure "GEMINI_API_KEY" is defined in your project's .env file.

  @override
  void initState() {
    super.initState();
    _addInitialGreeting();
  }

  void _addInitialGreeting() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final lang = Provider.of<LanguageProvider>(context, listen: false).currentLanguage;
      String greeting = "I am here, my dear. What troubles your heart?";
      if (lang == 'Hindi') greeting = "मैं यहाँ हूँ, प्रिय। तुम्हारे हृदय में क्या कष्ट है?";
      if (lang == 'Gujarati') greeting = "હું અહીં છું, વહાલા. તારા હૃદયમાં શું તકલીફ છે?";

      setState(() {
        _displayMessages.add({'role': 'krishna', 'text': greeting});
      });
    });
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _displayMessages.add({'role': 'user', 'text': text});
      _isLoading = true;
    });

    _messageController.clear();
    _scrollToBottom();

    // 1. Attempt AI Generation with Multiple Fallbacks
    bool aiSuccess = await _tryAiGeneration(text);

    // 2. If AI fails, use the Local Wisdom Engine (Ensures 100% response rate)
    if (!aiSuccess && mounted) {
      _generateLocalWisdomResponse(text);
    }
  }

  Future<bool> _tryAiGeneration(String userText) async {
    final String? apiKey = dotenv.env['GEMINI_API_KEY']?.trim();
    
    if (apiKey == null || apiKey.isEmpty) {
      debugPrint("AI Chatbot: No API Key found in .env file.");
      return false; 
    }
    
    // We try multiple models and API versions in a sequence
    final List<Map<String, String>> configs = [
      {'model': 'gemini-1.5-flash', 'version': 'v1'},
      {'model': 'gemini-1.5-flash-latest', 'version': 'v1'},
      {'model': 'gemini-pro', 'version': 'v1'},
    ];

    final prompt = "Role: Lord Krishna. Instruction: Provide spiritual guidance from Bhagavad Gita in the same language as the user. Message: $userText";

    for (var config in configs) {
      try {
        final model = GenerativeModel(
          model: config['model']!,
          apiKey: apiKey,
          requestOptions: RequestOptions(apiVersion: config['version']!),
        );

        final response = await model.generateContent([Content.text(prompt)]);
        final resultText = response.text;

        if (resultText != null && resultText.isNotEmpty && mounted) {
          setState(() {
            _displayMessages.add({'role': 'krishna', 'text': resultText});
            _isLoading = false;
          });
          _scrollToBottom();
          return true; // AI successfully responded
        }
      } catch (e) {
        debugPrint("AI Attempt failed (${config['model']}): $e");
      }
    }
    return false; // All AI attempts failed
  }

  /// THE LOCAL WISDOM ENGINE: Provides a stable, production-ready fallback
  void _generateLocalWisdomResponse(String userText) {
    final lang = Provider.of<LanguageProvider>(context, listen: false).currentLanguage;
    String response = "";
    final query = userText.toLowerCase();

    // Simplified Keyword Matching for Spiritual Guidance
    if (query.contains("anger") || query.contains("gussa") || query.contains("krodh")) {
      response = lang == 'Gujarati' 
          ? "ક્રોધથી સંમોહ પેદા થાય છે. શાંત રહો અને તમારા કર્તવ્ય પર ધ્યાન આપો. શ્રીકૃષ્ણ કહે છે કે ક્રોધ નરકનું દ્વાર છે."
          : lang == 'Hindi'
          ? "क्रोध से सम्मोह पैदा होता है। शांत रहें और अपने कर्तव्य पर ध्यान दें। श्रीकृष्ण कहते हैं कि क्रोध नरक का द्वार है।"
          : "Anger leads to clouding of judgment. Stay calm and focus on your duty. Krishna says anger is a gateway to self-destruction.";
    } else if (query.contains("future") || query.contains("scared") || query.contains("fear") || query.contains("darr")) {
      response = lang == 'Gujarati'
          ? "ભવિષ્યની ચિંતા ન કરો. જે થવાનું છે તે વિધાતાએ નક્કી કર્યું છે. માત્ર વર્તમાનમાં તમારા કર્મો પર ધ્યાન આપો."
          : lang == 'Hindi'
          ? "भविष्य की चिंता न करें। जो होना है वह विधाता ने तय किया है। केवल वर्तमान में अपने कर्मों पर ध्यान दें।"
          : "Do not worry about the future. Focus on your actions in the present. Krishna teaches us to perform our duty without worrying about the results.";
    } else if (query.contains("stress") || query.contains("tension") || query.contains("sad") || query.contains("dukhi")) {
      response = lang == 'Gujarati'
          ? "તમારું હૃદય મને અર્પણ કરો. હું તમને બધા દુઃખોમાંથી મુક્ત કરીશ. તમે એકલા નથી, હું હંમેશા તમારી સાથે છું."
          : lang == 'Hindi'
          ? "अपना हृदय मुझे अर्पित करें। मैं आपको सभी दुखों से मुक्त कर दूंगा। आप अकेले नहीं हैं, मैं हमेशा आपके साथ हूं।"
          : "Surrender your worries to me. I shall deliver you from all grief. You are never alone; I am always with you in your heart.";
    } else {
      response = lang == 'Gujarati'
          ? "પરિવર્તન એ સંસારનો નિયમ છે. જે તમારી સાથે થઈ રહ્યું છે તે સારા માટે છે. ધૈર્ય રાખો."
          : lang == 'Hindi'
          ? "परिवर्तन संसार का नियम है। जो आपके साथ हो रहा है वह अच्छे के लिए है। धैर्य रखें।"
          : "Change is the law of the universe. Whatever is happening is for the best. Have faith and continue your path of Dharma.";
    }

    setState(() {
      _displayMessages.add({'role': 'krishna', 'text': response});
      _isLoading = false;
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.orange),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(lang.translate('ai_chatbot'), style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(20),
              itemCount: _displayMessages.length,
              itemBuilder: (context, index) {
                final msg = _displayMessages[index];
                final isUser = msg['role'] == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.orange : const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    child: Text(
                      msg['text']!, 
                      style: TextStyle(
                        color: isUser ? Colors.white : Colors.black87, 
                        fontSize: 16,
                        height: 1.4,
                      )
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isLoading) const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: CircularProgressIndicator(color: Colors.orange),
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: "Ask Lord Krishna...",
                      hintStyle: const TextStyle(color: Colors.black38),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _sendMessage,
                  child: const CircleAvatar(
                    backgroundColor: Colors.orange,
                    radius: 25,
                    child: Icon(Icons.send, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
