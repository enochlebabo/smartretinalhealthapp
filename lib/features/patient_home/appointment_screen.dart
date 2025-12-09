import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class AppointmentScreen extends StatelessWidget {
  const AppointmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Appointments"),
          bottom: const TabBar(
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.blue,
            tabs: [
              Tab(text: "BOOK NEW"),
              Tab(text: "MY APPOINTMENTS"),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            BookAppointmentTab(),
            MyAppointmentsTab(),
          ],
        ),
      ),
    );
  }
}

// --- TAB 1: BOOKING FORM (Existing Logic) ---
class BookAppointmentTab extends StatefulWidget {
  const BookAppointmentTab({super.key});

  @override
  State<BookAppointmentTab> createState() => _BookAppointmentTabState();
}

class _BookAppointmentTabState extends State<BookAppointmentTab> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  final TextEditingController _reasonController = TextEditingController();
  final SupabaseClient supabase = Supabase.instance.client;
  bool _isLoading = false;

  Future<void> _bookAppointment() async {
    if (_selectedDay == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a date')));
      return;
    }
    
    setState(() => _isLoading = true);
    
    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw "User not logged in";

      await supabase.from('appointments').insert({
        'patient_id': user.id,
        'appointment_date': _selectedDay!.toIso8601String(),
        'reason': _reasonController.text,
        'status': 'pending'
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Request Sent! Check "My Appointments" tab.')),
        );
        _reasonController.clear();
        setState(() => _selectedDay = null);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.now(),
            lastDay: DateTime.utc(2030, 3, 14),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onFormatChanged: (format) => setState(() => _calendarFormat = format),
            onPageChanged: (focusedDay) => _focusedDay = focusedDay,
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _reasonController,
            decoration: const InputDecoration(
              labelText: "Reason for visit",
              border: OutlineInputBorder(),
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _bookAppointment,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: _isLoading 
                ? const CircularProgressIndicator(color: Colors.white) 
                : const Text("Send Request", style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}

// --- TAB 2: MY APPOINTMENTS LIST (New Feature) ---
class MyAppointmentsTab extends StatelessWidget {
  const MyAppointmentsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = Supabase.instance.client.auth.currentUser?.id;

    if (userId == null) return const Center(child: Text("Please log in"));

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: Supabase.instance.client
          .from('appointments')
          .stream(primaryKey: ['id'])
          .eq('patient_id', userId)
          .order('appointment_date', ascending: false),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        
        final appointments = snapshot.data!;
        if (appointments.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.event_busy, size: 60, color: Colors.grey.shade300),
                const SizedBox(height: 10),
                Text("No appointments yet", style: TextStyle(color: Colors.grey.shade500)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: appointments.length,
          itemBuilder: (context, index) {
            final apt = appointments[index];
            final date = DateTime.parse(apt['appointment_date']);
            final status = apt['status'] ?? 'pending';
            
            // Status Styling
            Color statusColor = Colors.orange;
            IconData statusIcon = Icons.hourglass_empty;
            String statusText = "PENDING";

            if (status == 'confirmed') {
              statusColor = Colors.green;
              statusIcon = Icons.check_circle;
              statusText = "APPROVED";
            } else if (status == 'cancelled') {
              statusColor = Colors.red;
              statusIcon = Icons.cancel;
              statusText = "DECLINED";
            }

            return Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: statusColor.withOpacity(0.3))),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.calendar_month, color: statusColor),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DateFormat('EEEE, MMM d, y').format(date),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              Text(
                                DateFormat('h:mm a').format(date),
                                style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            Icon(statusIcon, color: statusColor, size: 20),
                            const SizedBox(height: 4),
                            Text(
                              statusText,
                              style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ],
                        )
                      ],
                    ),
                    if (apt['reason'] != null && apt['reason'].toString().isNotEmpty) ...[
                      const Divider(height: 20),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Note: ${apt['reason']}",
                          style: TextStyle(color: Colors.grey.shade700, fontStyle: FontStyle.italic),
                        ),
                      ),
                    ]
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
