import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'features/diagnosis/upload_oct_screen.dart';
import 'features/auth/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://erxjuzmejamwspzcrvvm.supabase.co',
    anonKey: 'sb_publishable_C1NKX5DNpfhu5GkFi19VqA_u1001kP2',
  );

  runApp(const RetinalAIApp());
}

class RetinalAIApp extends StatelessWidget {
  const RetinalAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Retinal AI',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      // Change the 'home' property in MaterialApp:

home: Supabase.instance.client.auth.currentUser == null
    ? const LoginScreen()
    : const UploadOCTScreen(),
    );
  }
}
