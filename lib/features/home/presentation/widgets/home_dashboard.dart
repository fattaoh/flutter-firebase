import 'package:auth/features/notes/models/note_item.dart';
import 'package:auth/features/notes/services/note_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Halaman beranda yang menampilkan sapaan pengguna, ringkasan catatan, dan pintasan navigasi.
class HomeDashboard extends StatelessWidget {
  /// Membuat [HomeDashboard] untuk [user] dengan [noteService] dan callback [onNavigateToTab].
  const HomeDashboard({
    super.key,
    required this.user,
    required this.noteService,
    required this.onNavigateToTab,
  });

  /// Data pengguna Firebase yang sedang login.
  final User user;

  /// Service Firestore untuk membaca jumlah catatan secara real-time.
  final NoteService noteService;

  /// Callback untuk berpindah tab pada [NavigationBar] di `HomePage`.
  final ValueChanged<int> onNavigateToTab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayName = user.displayName?.trim();
    final greetingName = (displayName != null && displayName.isNotEmpty)
        ? displayName
        : (user.email ?? 'Pengguna');

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Beranda',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF171A2B), Color(0xFF353A63)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Halo, $greetingName',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Semua catatan dan aktivitas Anda, dalam satu ruang.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: Colors.white.withValues(alpha: 0.72),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Ringkasan',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  StreamBuilder<List<NoteItem>>(
                    stream: noteService.watchNotes(user.uid),
                    builder: (context, snapshot) {
                      final count = snapshot.data?.length ?? 0;
                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: const BorderSide(color: Color(0xFFECEEF5)),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(18),
                          leading: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAE9FF),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.note_alt_rounded,
                              color: Color(0xFF6C63FF),
                            ),
                          ),
                          title: const Text(
                            'Total Catatan',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text('$count catatan tersimpan'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => onNavigateToTab(1),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(color: Color(0xFFECEEF5)),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(18),
                      leading: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE9F7F2),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.person_outline_rounded,
                          color: Color(0xFF228866),
                        ),
                      ),
                      title: const Text(
                        'Profil Akun',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(user.email ?? 'Lihat detail akun'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => onNavigateToTab(2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
