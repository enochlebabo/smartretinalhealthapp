import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'doctor_chat_screen.dart';

class DoctorInboxScreen extends StatelessWidget {
  const DoctorInboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.teal,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Messages", style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14)),
              const SizedBox(height: 5),
              Text("Select Patient to Chat", style: GoogleFonts.poppins(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        
        Expanded(
          child: StreamBuilder<List<Map<String, dynamic>>>(
            // Fetch all profiles that are 'patient'
            stream: supabase
                .from('profiles')
                .stream(primaryKey: ['id'])
                .eq('role', 'patient')
                .order('full_name', ascending: true),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              
              final patients = snapshot.data!;
              if (patients.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person_off, size: 60, color: Colors.grey.shade300),
                      const SizedBox(height: 10),
                      Text("No patients found. and the moment", style: GoogleFonts.poppins(color: Colors.grey)),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: patients.length,
                itemBuilder: (context, index) {
                  final p = patients[index];
                  final name = p['full_name'] ?? 'Unknown Patient';
                  
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: Colors.teal.shade50,
                        child: Text(name[0].toUpperCase(), style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
                      ),
                      title: Text(name, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                      subtitle: const Text("Tap to send message", style: TextStyle(fontSize: 12, color: Colors.grey)),
                      trailing: const Icon(Icons.chat_bubble_outline, color: Colors.teal),
                      onTap: () {
                        // OPEN CHAT WITH THIS PATIENT
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => DoctorChatScreen(
                            otherUserId: p['id'],
                            otherUserName: name,
                          ),
                        ));
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
