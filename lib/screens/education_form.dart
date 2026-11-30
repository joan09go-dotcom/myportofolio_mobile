import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();

  
  String _institution = "";
  String _degree = "S1 (Sarjana)";
  String _faculty = "";
  String _location = ""; 
  String _startYearInput = "";
  String _endYearInput = "";

  bool _isSubmitting = false;

  final List<String> _degrees = [
    'SMA/SMK',
    'D3 (Diploma)',
    'S1 (Sarjana)',
    'S2 (Magister)',
    'S3 (Doktor)',
    'Sertifikasi / Kursus',
  ];


  String? _validateRequiredText(String? value, String label, int maxLength) {
    final trimmed = value?.trim() ?? "";
    if (trimmed.isEmpty) {
      return "$label tidak boleh kosong!";
    }
    if (trimmed.length > maxLength) {
      return "$label maksimal $maxLength karakter!";
    }
    return null;
  }

  String? _validateOptionalText(String? value, String label, int maxLength) {
    final trimmed = value?.trim() ?? "";
    if (trimmed.length > maxLength) {
      return "$label maksimal $maxLength karakter!";
    }
    return null;
  }

  String? _validateYear(String? value, String label, {bool isEndYear = false}) {
    final trimmed = value?.trim() ?? "";
    if (trimmed.isEmpty) {
      return isEndYear ? null : "$label tidak boleh kosong!";
    }
    final year = int.tryParse(trimmed);
    if (year == null || trimmed.length != 4 || year < 1950 || year > 2100) {
      return "Masukkan $label valid (4 digit, 1950-2100)!";
    }
    if (isEndYear) {
      final startYear = int.tryParse(_startYearInput.trim());
      if (startYear != null && year < startYear) {
        return "Tahun selesai tidak boleh lebih awal dari tahun mulai!";
      }
    }
    return null;
  }


  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final allowed = await ensureLoggedIn(context);

    if (!mounted || !allowed) {
      return;
    }

    
    final token = context.read<AuthState>().token;
    if (token == null) {
      return;
    }

    final endYearText = _endYearInput.trim();
    final newEducation = Education(
      institution: _institution.trim(),
      degree: _degree,
      faculty: _faculty.trim(),
      location: _location.trim(),
      startYear: int.parse(_startYearInput.trim()),
      endYear: endYearText.isEmpty ? null : int.parse(endYearText),
    );

    setState(() {
      _isSubmitting = true;
    });

    try {
      final created = await context.read<ApiClient>().createEducation(
        newEducation,
        token: token,
      );
      if (!mounted) {
        return;
      }

      final goToList = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Edukasi berhasil disimpan!'),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('ID: ${created.id ?? "-"}'),
                  Text('Institusi: ${created.institution}'),
                  Text('Jenjang: ${created.degree}'),
                  Text('Fakultas/Bidang: ${created.faculty}'),
                  Text('Lokasi: ${created.location}'),
                  Text('Periode: ${created.yearDisplay}'),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Tambah Lagi'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Lihat Daftar'),
              ),
            ],
          );
        },
      );

      if (!mounted) {
        return;
      }

      if (goToList == true) {
        await Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(
            builder: (context) => const EducationListScreen(),
          ),
          (route) => route.isFirst,
        );
      } else {
        
        _formKey.currentState!.reset();
        setState(() {
          _institution = "";
          _degree = "S1 (Sarjana)";
          _faculty = "";
          _location = "";
          _startYearInput = "";
          _endYearInput = "";
        });
      }
    } on ApiException catch (e) {
      
      if (!mounted) {
        return;
      }
      if (e.statusCode == 401) {
        await context.read<AuthState>().logout();
        if (!mounted) {
          return;
        }
        _showMessage('Sesi berakhir (401). Silakan login ulang.');
        await ensureLoggedIn(context);
      } else if (e.statusCode == 403) {
        
        _showMessage(
          'Akun ini tidak punya izin menambah data (hanya superuser).',
        );
      } else if (e.statusCode == 400) {
        
        _showMessage('Data tidak valid, periksa kembali isian (HTTP 400).');
      } else {
        _showMessage('Gagal menyimpan edukasi (HTTP ${e.statusCode}).');
      }
    } catch (_) {
    
      if (!mounted) {
        return;
      }
      _showMessage('Tidak dapat terhubung ke server.');
    } finally {
      // Selalu dijalankan: buka kunci tombol, berhasil maupun gagal.
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  /// Menampilkan SnackBar, menggantikan yang sedang tampil.
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // ---------------------------------------------------------------------------
  // TAMPILAN
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Center(child: Text('Add Education Form')),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: TextFormField(
                  decoration: InputDecoration(
                    hintText: "Contoh: Universitas Indonesia",
                    labelText: "Institusi",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (value) => _institution = value,
                  validator: (value) =>
                      _validateRequiredText(value, "Institusi", 255),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: "Jenjang / Gelar",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  initialValue: _degree,
                  items: _degrees.map((String degree) {
                    return DropdownMenuItem<String>(
                      value: degree,
                      child: Text(degree),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _degree = newValue;
                      });
                    }
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: TextFormField(
                  decoration: InputDecoration(
                    hintText: "Contoh: Ilmu Komputer (opsional)",
                    labelText: "Fakultas / Bidang Studi",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (value) => _faculty = value,
                  validator: (value) =>
                      _validateOptionalText(value, "Fakultas", 255),
                ),
              ),
              // [FASE 5] Field baru: location wajib diisi menurut API.
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: TextFormField(
                  decoration: InputDecoration(
                    hintText: "Contoh: Depok, Jawa Barat",
                    labelText: "Lokasi",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (value) => _location = value,
                  validator: (value) =>
                      _validateRequiredText(value, "Lokasi", 255),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: "YYYY",
                          labelText: "Tahun Mulai",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5.0),
                          ),
                        ),
                        onChanged: (value) => _startYearInput = value,
                        validator: (value) =>
                            _validateYear(value, "Tahun mulai"),
                      ),
                    ),
                    const SizedBox(width: 10.0),
                    Expanded(
                      child: TextFormField(
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: "YYYY (kosong = berlangsung)",
                          labelText: "Tahun Selesai",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5.0),
                          ),
                        ),
                        onChanged: (value) => _endYearInput = value,
                        validator: (value) => _validateYear(
                          value,
                          "Tahun selesai",
                          isEndYear: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12.0),
              Align(
                alignment: Alignment.center,
                child: ElevatedButton(
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.all(Colors.indigo),
                  ),
                  // null = tombol nonaktif selama request berjalan.
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          "Save",
                          style: TextStyle(color: Colors.white),
                        ),
                ),
              ),
              const SizedBox(height: 24.0),
            ],
          ),
        ),
      ),
    );
  }
}