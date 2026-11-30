import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/education.dart';

//Layar detail satu entri Education.
///
/// [StatelessWidget] karena hanya MENAMPILKAN data yang diterima lewat
/// constructor; tidak ada state yang berubah dan tidak ada request baru.
class EducationDetailScreen extends StatelessWidget {
  const EducationDetailScreen({required this.education, super.key});

  /// Objek yang dikirim dari layar daftar saat item diketuk.
  final Education education;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Education Detail'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      // SingleChildScrollView: aman di layar kecil / saat teks panjang.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  education.institution,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Divider(height: 32),
                // Seluruh field dari entri yang dipilih. Field kosong
                // ditampilkan sebagai "-" lewat helper _orDash.
                _DetailRow(label: 'Degree', value: _orDash(education.degree)),
                _DetailRow(label: 'Faculty', value: _orDash(education.faculty)),
                _DetailRow(label: 'Location', value: education.location),
                _DetailRow(
                  label: 'Start Year',
                  value: education.startYear.toString(),
                ),
                _DetailRow(
                  label: 'End Year',
                  // endYear null = masih berjalan.
                  value: education.endYear?.toString() ?? 'Present',
                ),
                _DetailRow(label: 'Period', value: _orDash(education.yearDisplay)),
                _DetailRow(
                  label: 'Status',
                  value: education.isOngoing ? 'Ongoing' : 'Completed',
                ),
                _DetailRow(label: 'ID', value: education.id ?? '-'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Mengganti string kosong dengan "-".
  static String _orDash(String value) => value.trim().isEmpty ? '-' : value;
}

/// Satu baris "label: nilai". Dipisah menjadi widget sendiri supaya
/// tampilan seragam dan kode build() di atas tidak berulang-ulang.
class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Lebar label tetap agar nilai-nilainya rata di satu kolom.
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
          ),
          // Expanded: teks panjang turun ke baris berikutnya, tidak overflow.
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}