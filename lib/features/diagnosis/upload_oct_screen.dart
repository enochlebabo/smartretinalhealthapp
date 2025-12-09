import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UploadOCTScreen extends StatefulWidget {
  const UploadOCTScreen({super.key});

  @override
  State<UploadOCTScreen> createState() => _UploadOCTScreenState();
}

class _UploadOCTScreenState extends State<UploadOCTScreen> {
  final SupabaseClient supabase = Supabase.instance.client;
  File? _imageFile;
  bool _isUploading = false;
  String? _currentScanId;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
        _currentScanId = null;
      });
    }
  }

  Future<void> _uploadAndAnalyze() async {
    if (_imageFile == null) return;
    final user = supabase.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('You must be logged in!')));
      return;
    }

    setState(() => _isUploading = true);

    try {
      // FIX 1: Add User ID to the filename (Required by Storage RLS)
      final fileName = '${user.id}/${DateTime.now().toIso8601String()}.jpg';
      
      // Upload
      await supabase.storage.from('oct-scans').upload(fileName, _imageFile!);
      final imageUrl = supabase.storage.from('oct-scans').getPublicUrl(fileName);

      // FIX 2: Include 'patient_id' in the insert (Required by Database RLS)
      final data = await supabase.from('scans').insert({
        'patient_id': user.id, // <--- CRITICAL FIX
        'image_url': imageUrl,
        'diagnosis_result': 'processing', 
      }).select().single();

      setState(() {
        _currentScanId = data['id'];
      });

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("New Scan"),
        actions: [
           // Logout Button
           IconButton(
             icon: const Icon(Icons.logout),
             onPressed: () async {
               await supabase.auth.signOut();
               if(mounted) Navigator.of(context).pushReplacementNamed('/');
             },
           )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.grey.shade50,
                ),
                child: _imageFile == null
                    ? const Center(child: Text("No Scan Selected", style: TextStyle(color: Colors.grey)))
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_imageFile!, fit: BoxFit.cover),
                      ),
              ),
            ),
            const SizedBox(height: 20),

            Expanded(
              flex: 1,
              child: _currentScanId == null
                  ? _buildInstructions()
                  : _buildRealTimeResult(),
            ),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.image),
                    label: const Text("Select Scan"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: (_isUploading || _imageFile == null) ? null : _uploadAndAnalyze,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade800, foregroundColor: Colors.white),
                    icon: _isUploading 
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.analytics_outlined),
                    label: Text(_isUploading ? "Uploading..." : "Analyze"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructions() {
    return const Center(
      child: Text("Upload OCT scan for analysis.", style: TextStyle(color: Colors.grey)),
    );
  }

  Widget _buildRealTimeResult() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: supabase
          .from('scans')
          .stream(primaryKey: ['id'])
          .eq('id', _currentScanId!), 
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        final scan = snapshot.data!.first;
        final status = scan['diagnosis_result'];
        final confidence = scan['confidence_score'];

        if (status == 'processing') {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              CircularProgressIndicator(),
              SizedBox(height: 10),
              Text("AI is analyzing...", style: TextStyle(fontWeight: FontWeight.w500)),
            ],
          );
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: status == 'Normal' ? Colors.green.shade50 : Colors.red.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: status == 'Normal' ? Colors.green.shade200 : Colors.red.shade200),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(status.toUpperCase(), 
                style: TextStyle(
                  fontSize: 32, fontWeight: FontWeight.bold,
                  color: status == 'Normal' ? Colors.green.shade800 : Colors.red.shade800
                )
              ),
              if (confidence != null)
                Text("Confidence: $confidence%", style: const TextStyle(fontSize: 16, color: Colors.black54)),
            ],
          ),
        );
      },
    );
  }
}
