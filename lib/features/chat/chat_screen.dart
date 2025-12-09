import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

// --- UPDATED API KEY ---
const String GEMINI_API_KEY = "AIzaSyB2Zu0VF0OdUFCBN5K3MiVI4DJN61Ggj8M";
const Color primaryBlue = Color.fromARGB(255, 85, 154, 233);

class Message {
  final String text;
  final bool isUser;
  Message({required this.text, required this.isUser});
}

class ChatBotProvider extends ChangeNotifier {
  final List<Message> _messages = [
    Message(text: "Hello! I am Retinal-AI. I can explain your diagnosis or answer eye health questions.", isUser: false)
  ];
  bool _isLoading = false;
  late final GenerativeModel _model;
  late final ChatSession _chat;

  ChatBotProvider() {
    _model = GenerativeModel(
      model: 'gemini-1.5-flash', 
      apiKey: GEMINI_API_KEY,
      systemInstruction: Content.text("You are Retinal-AI, a medical assistant. Answer concisely about ophthalmology."),
    );
    _chat = _model.startChat();
  }

  List<Message> get messages => _messages;
  bool get isLoading => _isLoading;

  Future<void> handleSend(String promptText) async {
    if (promptText.trim().isEmpty || _isLoading) return;

    _messages.add(Message(text: promptText, isUser: true));
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _chat.sendMessage(Content.text(promptText));
      final text = response.text;
      if (text == null) throw "No response.";
      _messages.add(Message(text: text, isUser: false));
    } catch (e) {
      _messages.add(Message(text: "Gemini ap.", isUser: false));
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ChatBotProvider(),
      child: Scaffold(
        appBar: AppBar(title: const Text('AI Assistant'), backgroundColor: Colors.white, foregroundColor: primaryBlue),
        body: Column(
          children: [
            Expanded(child: const MessageList()),
            const ChatInputArea(),
          ],
        ),
      ),
    );
  }
}

class MessageList extends StatelessWidget {
  const MessageList({super.key});

  @override
  Widget build(BuildContext context) {
    final chatBot = Provider.of<ChatBotProvider>(context);
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: chatBot.messages.length + (chatBot.isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < chatBot.messages.length) {
          final msg = chatBot.messages[index];
          return Align(
            alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              constraints: const BoxConstraints(maxWidth: 300),
              decoration: BoxDecoration(
                color: msg.isUser ? primaryBlue : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: MarkdownBody(
                data: msg.text, 
                styleSheet: MarkdownStyleSheet(p: TextStyle(color: msg.isUser ? Colors.white : Colors.black87)),
              ),
            ),
          );
        } else {
          return const Padding(padding: EdgeInsets.all(8.0), child: LinearProgressIndicator());
        }
      },
    );
  }
}

class ChatInputArea extends StatefulWidget {
  const ChatInputArea({super.key});
  @override
  State<ChatInputArea> createState() => _ChatInputAreaState();
}

class _ChatInputAreaState extends State<ChatInputArea> {
  final _ctrl = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final bot = Provider.of<ChatBotProvider>(context, listen: false);
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _ctrl,
              decoration: InputDecoration(
                hintText: "Ask about eye health...",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              ),
            ),
          ),
          const SizedBox(width: 8),
          FloatingActionButton(
            mini: true,
            backgroundColor: primaryBlue,
            child: const Icon(Icons.send, color: Colors.white),
            onPressed: () {
              if (_ctrl.text.isNotEmpty) {
                bot.handleSend(_ctrl.text);
                _ctrl.clear();
              }
            },
          )
        ],
      ),
    );
  }
}
