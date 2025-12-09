import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../diagnosis/upload_oct_screen.dart';
import '../chat/chat_screen.dart';
import 'scan_history_tab.dart';
import 'appointment_screen.dart';
import 'profile_screen.dart';
import '../communication/doctor_chat_screen.dart';

class PatientHomeScreen extends StatefulWidget {
  const PatientHomeScreen({super.key});

  @override
  State<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen> {
  int _selectedIndex = 0;
  final SupabaseClient supabase = Supabase.instance.client;

  final List<Widget> _pages = [
    const HomeDashboardTab(),
    const ScanHistoryTab(),
    const ChatScreen(), 
    const ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      // FIX 1: Added Drawer so you have a menu option
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF1E88E5)),
              accountName: Text("Retinal-AI"),
              accountEmail: Text("Patient Portal"),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.health_and_safety, color: Color(0xFF1E88E5)),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () async {
                await supabase.auth.signOut();
                if (mounted) Navigator.of(context).pushReplacementNamed('/');
              },
            ),
          ],
        ),
      ),
      appBar: AppBar(
        title: Text(
          _selectedIndex == 0 ? "Retinal-AI" : 
          _selectedIndex == 1 ? "History" :
          _selectedIndex == 2 ? "AI Chat" : "Profile",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: _selectedIndex == 0 ? const Color(0xFF1565C0) : Colors.white,
        foregroundColor: _selectedIndex == 0 ? Colors.white : Colors.black,
        // FIX 2: Removed 'automaticallyImplyLeading: false' so the Back/Menu button appears!
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)]),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          selectedItemColor: const Color(0xFF1E88E5),
          unselectedItemColor: Colors.grey.shade400,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.history_rounded), label: "History"),
            BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: "Chat"),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: "Profile"),
          ],
        ),
      ),
    );
  }
}

class HomeDashboardTab extends StatelessWidget {
  const HomeDashboardTab({super.key});

  void _contactClinic(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Clinic Info", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const ListTile(leading: Icon(Icons.phone, color: Colors.green), title: Text("+91 98765 43210")),
            const ListTile(leading: Icon(Icons.location_on, color: Colors.red), title: Text("Science City, Health Valley")),
          ],
        ),
      ),
    );
  }

  Future<void> _contactDoctor(BuildContext context) async {
    final supabase = Supabase.instance.client;
    final response = await supabase.from('profiles').select().eq('role', 'clinician').limit(1).maybeSingle();
    if (response != null && context.mounted) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => DoctorChatScreen(otherUserId: response['id'], otherUserName: "Dr. ${response['full_name']}")));
    } else if(context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("No doctors available.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    String name = user?.email?.split('@')[0] ?? "Patient";

    return SingleChildScrollView(
      child: Column(
        children: [
          // FIX 3: Smaller, Compact Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 25),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF1565C0), Color(0xFF42A5F5)]),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Hello, $name", style: GoogleFonts.poppins(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                Text("Your eye health dashboard", style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // FIX 4: Smaller Main Card (Height 130 instead of 160)
                InkWell(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const UploadOCTScreen())),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    height: 130, 
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.blue.shade100),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(6)),
                                child: const Text("NEW SCAN", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(height: 8),
                              Text("Start Diagnosis", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue.shade900)),
                            ],
                          ),
                        ),
                        const Icon(Icons.add_a_photo, size: 50, color: Colors.blue),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                Align(alignment: Alignment.centerLeft, child: Text("Quick Actions", style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold))),
                const SizedBox(height: 10),

                // FIX 5: Smaller Grid Items (AspectRatio 1.6 makes them shorter)
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.6, 
                  children: [
                    _buildActionCard(context, Icons.calendar_month, "Book Appt", Colors.green, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AppointmentScreen()))),
                    _buildActionCard(context, Icons.chat, "AI Chat", Colors.purple, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatScreen()))),
                    _buildActionCard(context, Icons.assignment, "Reports", Colors.orange, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ScanHistoryTab()))),
                    _buildActionCard(context, Icons.local_hospital, "Clinic", Colors.teal, () => _contactClinic(context)),
                  ],
                ),
                
                const SizedBox(height: 20),
                
                // Contact Doctor Button
                ListTile(
                  onTap: () => _contactDoctor(context),
                  tileColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
                  leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.indigo.shade50, shape: BoxShape.circle), child: const Icon(Icons.message, color: Colors.indigo)),
                  title: Text("Chat with Doctor", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, IconData icon, String title, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 4, offset: const Offset(0, 2))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 6),
            Text(title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87)),
          ],
        ),
      ),
    );
  }
}
