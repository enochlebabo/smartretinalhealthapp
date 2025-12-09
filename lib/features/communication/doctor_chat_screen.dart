import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:google_fonts/google_fonts.dart';

class DoctorChatScreen extends StatefulWidget {
  final String otherUserId;
  final String otherUserName;

  const DoctorChatScreen({super.key, required this.otherUserId, required this.otherUserName});

  @override
  State<DoctorChatScreen> createState() => _DoctorChatScreenState();
}

class _DoctorChatScreenState extends State<DoctorChatScreen> {
  final SupabaseClient supabase = Supabase.instance.client;
  List<types.Message> _messages = [];
  late final types.User _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = types.User(id: supabase.auth.currentUser!.id);
    _loadMessages();
  }

  void _loadMessages() {
    // Listen to database changes in REAL-TIME
    supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false) // Newest first
        .listen((List<Map<String, dynamic>> data) {
          
      // Filter for messages between these two users only
      final filtered = data.where((msg) => 
        (msg['sender_id'] == _currentUser.id && msg['receiver_id'] == widget.otherUserId) ||
        (msg['sender_id'] == widget.otherUserId && msg['receiver_id'] == _currentUser.id)
      ).toList();

      final parsedMessages = filtered.map((msg) {
        return types.TextMessage(
          author: types.User(id: msg['sender_id']),
          createdAt: DateTime.parse(msg['created_at']).millisecondsSinceEpoch,
          id: msg['id'],
          text: msg['content'],
        );
      }).toList();

      if (mounted) {
        setState(() {
          _messages = parsedMessages;
        });
      }
    });
  }

  Future<void> _handleSendPressed(types.PartialText message) async {
    // Send to Supabase
    await supabase.from('messages').insert({
      'sender_id': _currentUser.id,
      'receiver_id': widget.otherUserId,
      'content': message.text,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Chat with ${widget.otherUserName}", style: GoogleFonts.poppins(fontSize: 16)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: Chat(
        messages: _messages,
        onSendPressed: _handleSendPressed,
        user: _currentUser,
        showUserAvatars: true,
        showUserNames: true,
        theme: const DefaultChatTheme(
          primaryColor: Color(0xFF1E88E5),
          inputBackgroundColor: Color(0xFFF5F5F5),
          backgroundColor: Colors.white,
        ),
      ),
    );
  }
}
