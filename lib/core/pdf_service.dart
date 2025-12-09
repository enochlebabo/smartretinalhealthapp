import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:http/http.dart' as http;

class PdfService {
  static Future<void> generateAndPrintReport({
    required String patientName,
    required String date,
    required String imageUrl,
    required String diagnosis,
    required double? confidence, // Nullable now
  }) async {
    final doc = pw.Document();

    // 1. Download Image (Handle errors if image upload failed)
    pw.MemoryImage? octImage;
    try {
      final response = await http.get(Uri.parse(imageUrl));
      if (response.statusCode == 200) {
        octImage = pw.MemoryImage(response.bodyBytes);
      }
    } catch (e) {
      // If image fails, we continue without it
    }

    // 2. Determine Report Status
    final isProcessing = diagnosis.toLowerCase() == 'processing' || diagnosis.toLowerCase() == 'pending';
    final reportTitle = isProcessing ? "PRELIMINARY REPORT" : "DIAGNOSIS REPORT";
    final statusColor = isProcessing ? PdfColors.orange700 : (diagnosis == 'Normal' ? PdfColors.green700 : PdfColors.red700);

    // 3. Build PDF
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("RETINAL-AI", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: statusColor),
                      borderRadius: pw.BorderRadius.circular(5),
                    ),
                    child: pw.Text(reportTitle, style: pw.TextStyle(fontSize: 12, color: statusColor, fontWeight: pw.FontWeight.bold)),
                  )
                ],
              ),
              pw.Divider(thickness: 2),
              pw.SizedBox(height: 20),

              // Patient Info
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Patient: $patientName", style: pw.TextStyle(fontSize: 16)),
                  pw.Text("Date: $date", style: pw.TextStyle(fontSize: 16)),
                ],
              ),
              pw.SizedBox(height: 30),

              // Image Section
              pw.Container(
                height: 250,
                width: double.infinity,
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400),
                  color: PdfColors.grey100,
                ),
                child: octImage != null 
                    ? pw.Center(child: pw.Image(octImage, fit: pw.BoxFit.contain))
                    : pw.Center(child: pw.Text("Image unavailable or loading...", style: pw.TextStyle(color: PdfColors.grey))),
              ),
              pw.SizedBox(height: 30),

              // Result Box
              pw.Container(
                padding: const pw.EdgeInsets.all(20),
                decoration: pw.BoxDecoration(
                  color: isProcessing ? PdfColors.orange50 : PdfColors.grey100,
                  borderRadius: pw.BorderRadius.circular(10),
                  border: isProcessing ? pw.Border.all(color: PdfColors.orange200) : null,
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text("STATUS / DIAGNOSIS:", style: pw.TextStyle(fontSize: 14, color: PdfColors.grey700)),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          isProcessing ? "ANALYSIS IN PROGRESS" : diagnosis.toUpperCase(), 
                          style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: statusColor)
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text("CONFIDENCE SCORE:", style: pw.TextStyle(fontSize: 14, color: PdfColors.grey700)),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          isProcessing || confidence == null ? "Pending..." : "${confidence.toStringAsFixed(1)}%", 
                          style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              if (isProcessing) ...[
                pw.SizedBox(height: 20),
                pw.Text(
                  "Note: The AI analysis for this scan is currently queued or processing. Please check back later for the final diagnostic result and confidence score.",
                  style: pw.TextStyle(fontSize: 12, color: PdfColors.orange800, fontStyle: pw.FontStyle.italic),
                ),
              ],

              pw.Spacer(),
              
              // Footer
              pw.Divider(),
              pw.Text(
                "Retinal-AI System | Generated on ${DateTime.now().toString().split('.')[0]}",
                style: pw.TextStyle(fontSize: 10, color: PdfColors.grey500),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Report_$patientName.pdf',
    );
  }
}
