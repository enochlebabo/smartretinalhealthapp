import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../patient_home/patient_home_screen.dart';
import '../clinician_dashboard/dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final SupabaseClient supabase = Supabase.instance.client;
  
  // Controllers
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController(); // New Name Field
  
  // State
  bool _isRegistering = false; // Toggle between Login/Register
  bool _isLoading = false;
  String _selectedRole = 'patient'; // Default role

  // --- LOGIC: HANDLE NAVIGATION AFTER AUTH ---
  Future<void> _handleNavigation() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      // Fetch profile to check role
      final data = await supabase
          .from('profiles')
          .select('role')
          .eq('id', user.id)
          .maybeSingle();

      final role = data?['role'] ?? 'patient';

      if (mounted) {
        if (role == 'clinician') {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const ClinicianDashboard()),
          );
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const PatientHomeScreen()),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Nav Error: $e')));
      }
    }
  }

  // --- LOGIC: LOGIN ---
  Future<void> _signIn() async {
    setState(() => _isLoading = true);
    try {
      await supabase.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      await _handleNavigation();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Login Failed: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- LOGIC: REGISTER (NEW) ---
  Future<void> _signUp() async {
    setState(() => _isLoading = true);
    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();
      final name = _nameController.text.trim();

      if (name.isEmpty) throw "Please enter your full name.";

      // 1. Create Auth User
      final AuthResponse res = await supabase.auth.signUp(
        email: email,
        password: password,
      );

      final user = res.user;
      if (user != null) {
        // 2. Create Profile Row with Selected Role
        await supabase.from('profiles').insert({
          'id': user.id,
          'full_name': name,
          'role': _selectedRole, 
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Account Created! Logging you in...')),
          );
          await _handleNavigation(); // Auto-login after register
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Registration Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo Area
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.remove_red_eye, size: 60, color: Color(0xFF1E88E5)),
              ),
              const SizedBox(height: 20),
              Text(
                "Retinal-AI Portal", 
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.blue.shade900)
              ),
              const SizedBox(height: 10),
              Text(
                _isRegistering ? "Create your account" : "Welcome back",
                style: const TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const SizedBox(height: 40),

              // --- FORM FIELDS ---
              
              // Name Field (Only show if Registering)
              if (_isRegistering) ...[
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 15),
                
                // Role Selection Dropdown
                DropdownButtonFormField<String>(
                  value: _selectedRole,
                  decoration: InputDecoration(
                    labelText: 'I am a...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.work_outline),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'patient', child: Text("Patient")),
                    DropdownMenuItem(value: 'clinician', child: Text("Clinician (Doctor)")),
                  ], 
                  onChanged: (val) => setState(() => _selectedRole = val!),
                ),
                const SizedBox(height: 15),
              ],

              // Email & Password (Always Visible)
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Email Address',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: 30),

              // --- ACTION BUTTON ---
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : (_isRegistering ? _signUp : _signIn),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E88E5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                  ),
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white) 
                    : Text(
                        _isRegistering ? "Register Now" : "Login",
                        style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                ),
              ),

              const SizedBox(height: 20),

              // --- TOGGLE BUTTON ---
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_isRegistering ? "Already have an account?" : "Don't have an account?"),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _isRegistering = !_isRegistering;
                        _nameController.clear(); // Clear name when switching
                      });
                    },
                    child: Text(_isRegistering ? "Login" : "Register"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
