import 'package:auth/core/services/session_storage_service.dart';
import 'package:auth/features/auth/presentation/pages/auth_gate.dart';
import 'package:auth/firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

/// Titik masuk utama aplikasi Flutter.
Future<void> main() async {
  // Pastikan binding Flutter siap sebelum memanggil plugin native/asinkron.
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase menggunakan konfigurasi platform dari FlutterFire CLI.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Jika pengguna sebelumnya tidak mencentang "Simpan login",
  // keluarkan sesi Firebase secara otomatis saat aplikasi dibuka ulang.
  final sessionStorage = SessionStorageService();
  final saveLogin = await sessionStorage.isSaveLoginEnabled();
  if (!saveLogin && FirebaseAuth.instance.currentUser != null) {
    await sessionStorage.clearSessionOnSignOut();
    await FirebaseAuth.instance.signOut();
  }

  runApp(const MyApp());
}

/// Widget akar aplikasi dengan konfigurasi tema Material 3 dan [AuthGate].
class MyApp extends StatelessWidget {
  /// Membuat instance [MyApp].
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auth App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F8FC),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: Color(0xFF171A2B),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE3E6EF)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE3E6EF)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xFF6C63FF),
              width: 1.5,
            ),
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}
