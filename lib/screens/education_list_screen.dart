import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_detail_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

/// Layar daftar Education. Datanya diambil dari server (GET publik),
/// jadi bisa dibuka tanpa login.
///
/// Dibuat [StatefulWidget] karena kita perlu MENYIMPAN Future di dalam
/// state, supaya request tidak diulang setiap widget dibangun ulang.
class EducationListScreen extends StatefulWidget {
  const EducationListScreen({super.key});

  @override
  State<EducationListScreen> createState() => _EducationListScreenState();
}

class _EducationListScreenState extends State<EducationListScreen> {
  /// Hasil request yang SEDANG/SUDAH berjalan. `late` berarti nilainya
  /// diisi nanti (di initState), bukan saat objek dibuat.
  late Future<List<Education>> _educationsFuture;

  @override
  void initState() {
    super.initState();
    // Future dibuat SEKALI di sini. Kalau dibuat di build(), setiap
    // rebuild (rotasi layar, setState, keyboard muncul, dll.) akan
    // mengirim ulang request HTTP.
    // Catatan: di initState pakai context.read (bukan watch).
    _educationsFuture = context.read<ApiClient>().getEducations();
  }

  /// Dipakai oleh pull-to-refresh DAN tombol Retry.
  /// Membuat request baru lalu menyimpannya, sehingga FutureBuilder
  /// otomatis menampilkan ulang loading -> data/error.
  Future<void> _reload() async {
    final future = context.read<ApiClient>().getEducations();
    setState(() {
      _educationsFuture = future;
    });
    // `await` supaya animasi RefreshIndicator berputar sampai selesai.
    // try/catch supaya error tidak "bocor" sebagai unhandled exception;
    // error-nya sudah ditampilkan oleh FutureBuilder (snapshot.hasError).
    try {
      await future;
    } catch (_) {
      // Sengaja dikosongkan.
    }
  }

  /// Mengubah error teknis menjadi pesan yang ramah pengguna, supaya
  /// body mentah server (bisa berupa halaman error HTML) tidak tampil.
  String _friendlyError(Object error) {
    if (error is ApiException) {
      return 'Server membalas dengan error (${error.statusCode}).';
    }
    return 'Tidak dapat terhubung ke server. Periksa koneksi dan alamat API.';
  }

  /// Teks periode, mis. "2025 — Present". Pakai nilai dari server, dan
  /// susun sendiri kalau ternyata kosong.
  String _period(Education e) {
    if (e.yearDisplay.isNotEmpty) {
      return e.yearDisplay;
    }
    return '${e.startYear} — ${e.endYear ?? 'Present'}';
  }

  /// Gabungkan degree dan faculty yang tidak kosong, mis. "S1 • Ilmu Komputer".
  String _degreeLine(Education e) {
    return [e.degree, e.faculty].where((s) => s.isNotEmpty).join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements: Education'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      // FutureBuilder "mendengarkan" Future dan membangun ulang UI sesuai
      // kondisinya: waiting -> error -> data.
      body: FutureBuilder<List<Education>>(
        future: _educationsFuture,
        builder: (context, snapshot) {
          // 1) LOADING: request belum selesai.
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2) ERROR: Future selesai dengan exception (mis. ApiException).
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Failed to load education: '
                      '${_friendlyError(snapshot.error!)}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final educations = snapshot.data ?? const <Education>[];

          // 3) EMPTY: sukses, tetapi tidak ada data.
          // Dibungkus RefreshIndicator + widget yang BISA di-scroll, kalau
          // tidak pull-to-refresh tidak akan berfungsi pada daftar kosong.
          if (educations.isEmpty) {
            return RefreshIndicator(
              onRefresh: _reload,
              child: ListView(
                // AlwaysScrollable: tetap bisa ditarik walau isinya pendek.
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 160),
                  Center(child: Text('No education found.')),
                ],
              ),
            );
          }

          // 4) DATA: tampilkan daftar. ListView.builder hanya membangun
          // item yang terlihat di layar, jadi efisien untuk daftar panjang.
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: educations.length,
              itemBuilder: (context, index) {
                final education = educations[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.school, color: Colors.indigo),
                    title: Text(
                      education.institution,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      [
                        _degreeLine(education),
                        _period(education),
                      ].where((s) => s.isNotEmpty).join('\n'),
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.chevron_right),
                    // Kirim OBJEK yang sudah ada ke layar detail, jadi
                    // tidak perlu request tambahan ke server.
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              EducationDetailScreen(education: education),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}