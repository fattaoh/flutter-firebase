import 'package:auth/features/auth/services/auth_service.dart';
import 'package:auth/features/home/presentation/widgets/home_dashboard.dart';
import 'package:auth/features/notes/presentation/pages/note_page.dart';
import 'package:auth/features/notes/services/note_service.dart';
import 'package:auth/features/profile/presentation/pages/profile_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Kerangka utama aplikasi setelah pengguna login dan terverifikasi.
///
/// Menyediakan navigasi bawah ([NavigationBar]) untuk berpindah antara
/// tab Beranda, Catatan, dan Profil sambil menjaga state setiap tab dengan [IndexedStack].
class HomePage extends StatefulWidget {
  /// Membuat [HomePage] untuk pengguna [user].
  const HomePage({
    super.key,
    required this.user,
    this.authService,
    this.noteService,
  });

  /// Data pengguna Firebase yang sedang aktif.
  final User user;

  /// Service autentikasi opsional (untuk diteruskan ke [ProfilePage]).
  final AuthService? authService;

  /// Service catatan Firestore opsional.
  final NoteService? noteService;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  late final NoteService _noteService;

  @override
  void initState() {
    super.initState();
    _noteService = widget.noteService ?? NoteService();
  }

  /// Mengubah tab aktif berdasarkan indeks destinasi yang dipilih.
  void _onTabSelected(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeDashboard(
        user: widget.user,
        noteService: _noteService,
        onNavigateToTab: _onTabSelected,
      ),
      NotePage(
        userId: widget.user.uid,
        noteService: _noteService,
      ),
      ProfilePage(
        user: widget.user,
        authService: widget.authService,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 700;
          final bar = NavigationBar(
            height: isWide ? 72 : 68,
            elevation: 0,
            backgroundColor: Colors.white,
            indicatorColor: const Color(0xFFEAE9FF),
            selectedIndex: _selectedIndex,
            onDestinationSelected: _onTabSelected,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Beranda',
              ),
              NavigationDestination(
                icon: Icon(Icons.note_alt_outlined),
                selectedIcon: Icon(Icons.note_alt_rounded),
                label: 'Catatan',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profil',
              ),
            ],
          );
          return DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFECEEF5))),
            ),
            child: isWide
                ? Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: bar,
                    ),
                  )
                : bar,
          );
        },
      ),
    );
  }
}
