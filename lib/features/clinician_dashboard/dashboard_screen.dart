import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../communication/doctor_inbox_screen.dart'; // NEW IMPORT

class ClinicianDashboard extends StatefulWidget {
  const ClinicianDashboard({super.key});

  @override
  State<ClinicianDashboard> createState() => _ClinicianDashboardState();
}

class _ClinicianDashboardState extends State<ClinicianDashboard> {
  int _selectedIndex = 0;
  final SupabaseClient supabase = Supabase.instance.client;

  final List<Widget> _pages = [
    const PatientQueueTab(),
    const AppointmentManagerTab(),
    const DoctorInboxScreen(), // NEW PAGE
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: Colors.teal),
              accountName: const Text("Clinician Portal"),
              accountEmail: Text(supabase.auth.currentUser?.email ?? "Doctor"),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.medical_services, color: Colors.teal),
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
          _selectedIndex == 0 ? "Patient Queue" : 
          _selectedIndex == 1 ? "Schedule" : "Messages",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          selectedItemColor: Colors.teal,
          unselectedItemColor: Colors.grey.shade400,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.people_alt_rounded), label: "Scans"),
            BottomNavigationBarItem(icon: Icon(Icons.calendar_month_rounded), label: "Appointments"),
            BottomNavigationBarItem(icon: Icon(Icons.message_rounded), label: "Inbox"), // NEW TAB
          ],
        ),
      ),
    );
  }
}

// ... (Rest of your tabs: PatientQueueTab & AppointmentManagerTab logic remains below, unchanged)
// I will rewrite them here so the file is complete.

class PatientQueueTab extends StatelessWidget {
  const PatientQueueTab({super.key});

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
              Text("Overview", style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14)),
              const SizedBox(height: 5),
              Text("Review Incoming Scans", style: GoogleFonts.poppins(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        
        Expanded(
          child: StreamBuilder<List<Map<String, dynamic>>>(
            stream: supabase.from('scans').stream(primaryKey: ['id']).order('created_at', ascending: false),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              final scans = snapshot.data!;
              if (scans.isEmpty) return Center(child: Text("No scans to review.", style: GoogleFonts.poppins(color: Colors.grey)));

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: scans.length,
                itemBuilder: (context, index) {
                  final scan = scans[index];
                  final status = scan['diagnosis_result'] ?? 'pending';
                  final confidence = scan['confidence_score'];
                  final date = DateTime.parse(scan['created_at']);
                  
                  Color statusColor = Colors.orange;
                  Color statusBg = Colors.orange.shade50;
                  if (status == 'Normal') {
                    statusColor = Colors.green;
                    statusBg = Colors.green.shade50;
                  } else if (status != 'processing') {
                    statusColor = Colors.red;
                    statusBg = Colors.red.shade50;
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 4, offset: const Offset(0, 2))],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: Container(
                        width: 60, height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          image: DecorationImage(image: NetworkImage(scan['image_url']), fit: BoxFit.cover),
                        ),
                      ),
                      title: Row(
                        children: [
                          Text(status.toString().toUpperCase(), style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87)),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(4)),
                            child: Text("${confidence != null ? confidence.toString() : '0'}%", style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
                          )
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text("Uploaded: ${DateFormat('MMM d, h:mm a').format(date)}", style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                      ),
                      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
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

class AppointmentManagerTab extends StatelessWidget {
  const AppointmentManagerTab({super.key});

  @override
  Widget build(BuildContext context) {
    final stream = Supabase.instance.client
        .from('appointments')
        .stream(primaryKey: ['id'])
        .order('appointment_date', ascending: true);

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            color: Colors.teal,
            padding: const EdgeInsets.only(bottom: 10),
            child: TabBar(
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              tabs: const [ Tab(text: "PENDING"), Tab(text: "APPROVED") ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: stream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                
                final allAppts = snapshot.data!;
                final pendingList = allAppts.where((a) => a['status'] == 'pending').toList();
                final approvedList = allAppts.where((a) => a['status'] == 'confirmed').toList();

                return TabBarView(
                  children: [
                    _buildAppointmentList(context, pendingList, isPending: true),
                    _buildAppointmentList(context, approvedList, isPending: false),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentList(BuildContext context, List<Map<String, dynamic>> appointments, {required bool isPending}) {
    if (appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isPending ? Icons.inbox_outlined : Icons.check_circle_outline, size: 60, color: Colors.grey.shade300),
            const SizedBox(height: 10),
            Text(isPending ? "All caught up!" : "No schedule yet.", style: GoogleFonts.poppins(color: Colors.grey.shade500)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: appointments.length,
      itemBuilder: (context, index) {
        final apt = appointments[index];
        final date = DateTime.parse(apt['appointment_date']);
        
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isPending ? Colors.orange.shade100 : Colors.teal.shade100),
            boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 6, offset: const Offset(0, 3))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: isPending ? Colors.orange.shade50 : Colors.teal.shade50, borderRadius: BorderRadius.circular(10)),
                    child: Icon(Icons.calendar_today, color: isPending ? Colors.orange : Colors.teal, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(DateFormat('EEEE, MMM d').format(date), style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(DateFormat('h:mm a').format(date), style: GoogleFonts.poppins(color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                ],
              ),
              const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
              Text("Patient Note:", style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
              Text(apt['reason'] ?? "Routine Checkup", style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87)),
              
              const SizedBox(height: 16),
              
              if (isPending)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red), foregroundColor: Colors.red),
                        onPressed: () => _updateStatus(context, apt['id'], 'cancelled'),
                        child: const Text("Decline"),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                        onPressed: () => _updateStatus(context, apt['id'], 'confirmed'),
                        child: const Text("Accept"),
                      ),
                    ),
                  ],
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(color: Colors.teal.shade50, borderRadius: BorderRadius.circular(8)),
                  child: Center(child: Text("CONFIRMED", style: GoogleFonts.poppins(color: Colors.teal, fontWeight: FontWeight.bold, letterSpacing: 1))),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _updateStatus(BuildContext context, String id, String newStatus) async {
    await Supabase.instance.client.from('appointments').update({'status': newStatus}).eq('id', id);
    if(context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(newStatus == 'confirmed' ? "Appointment Approved" : "Appointment Declined")));
    }
  }
}
