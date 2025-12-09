import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final userId = user?.id;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: userId == null 
          ? const Text("Not logged in")
          : FutureBuilder<Map<String, dynamic>?>(
              // FIX: Wrapped in an async closure to return a strict Future type
              future: () async {
                final data = await Supabase.instance.client
                    .from('profiles')
                    .select()
                    .eq('id', userId)
                    .maybeSingle();
                return data;
              }(), 
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                }

                if (snapshot.hasError || !snapshot.hasData) {
                  return const Text("Error loading profile");
                }

                final profile = snapshot.data!;
                final name = profile['full_name'] ?? 'User';
                final role = profile['role'] ?? 'Patient';
                final email = user?.email ?? '';

                return Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Avatar
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.blue.shade100, width: 4),
                        ),
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.blue.shade50,
                          child: Text(
                            name.isNotEmpty ? name[0].toUpperCase() : 'U',
                            style: GoogleFonts.poppins(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.blue),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      // Name & Email
                      Text(
                        name,
                        style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        email,
                        style: GoogleFonts.poppins(color: Colors.grey, fontSize: 14),
                      ),
                      const SizedBox(height: 10),
                      
                      // Role Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: role == 'clinician' ? Colors.teal.shade50 : Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: role == 'clinician' ? Colors.teal.shade200 : Colors.blue.shade200
                          ),
                        ),
                        child: Text(
                          role.toString().toUpperCase(),
                          style: TextStyle(
                            color: role == 'clinician' ? Colors.teal : Colors.blue,
                            fontWeight: FontWeight.bold,
                            fontSize: 12
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 40),
                      
                      _buildProfileOption(Icons.person_outline, "Edit Profile", () {}),
                      _buildProfileOption(Icons.lock_outline, "Change Password", () {}),
                      
                      const Divider(height: 40),
                      
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await Supabase.instance.client.auth.signOut();
                            if (context.mounted) {
                              Navigator.of(context).pushReplacementNamed('/');
                            }
                          },
                          icon: const Icon(Icons.logout, color: Colors.red),
                          label: const Text("Log Out", style: TextStyle(color: Colors.red)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.red),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
      ),
    );
  }

  Widget _buildProfileOption(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: Colors.black87, size: 20),
      ),
      title: Text(title, style: GoogleFonts.poppins(fontSize: 15)),
      trailing: const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }
}
