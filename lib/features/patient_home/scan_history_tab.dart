import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import '../../core/pdf_service.dart';

class ScanHistoryTab extends StatelessWidget {
  const ScanHistoryTab({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    final userEmail = Supabase.instance.client.auth.currentUser?.email ?? "Unknown";

    if (userId == null) return const Center(child: Text("Please log in"));

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: Supabase.instance.client
            .from('scans')
            .stream(primaryKey: ['id'])
            .eq('patient_id', userId)
            .order('created_at', ascending: false),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final scans = snapshot.data!;
          if (scans.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text("No records found", style: TextStyle(color: Colors.grey.shade600)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: scans.length,
            itemBuilder: (context, index) {
              final scan = scans[index];
              final date = DateTime.parse(scan['created_at']);
              final formattedDate = DateFormat('MMM d, y • h:mm a').format(date);
              final status = scan['diagnosis_result'] ?? 'Pending';
              final confidence = scan['confidence_score']; // Can be null

              Color statusColor = Colors.orange;
              if (status == 'Normal') statusColor = Colors.green;
              if (status != 'Normal' && status != 'processing' && status != 'pending') statusColor = Colors.red;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      scan['image_url'],
                      width: 60, height: 60, fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => Container(color: Colors.grey, width: 60, height: 60, child: const Icon(Icons.broken_image)),
                    ),
                  ),
                  title: Text(
                    status.toString().toUpperCase(),
                    style: TextStyle(fontWeight: FontWeight.bold, color: statusColor),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(formattedDate, style: const TextStyle(fontSize: 12)),
                      if (confidence != null)
                        Text("Confidence: ${confidence}%", style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.print, color: Colors.blue),
                    tooltip: "Generate Report",
                    onPressed: () {
                      // ALLOW PRINTING ALWAYS (Even if processing)
                      PdfService.generateAndPrintReport(
                        patientName: userEmail.split('@')[0],
                        date: DateFormat('yyyy-MM-dd').format(date),
                        imageUrl: scan['image_url'],
                        diagnosis: status,
                        confidence: (confidence is int) ? confidence.toDouble() : (confidence ?? null),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
