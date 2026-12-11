import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class MahasiswaPage extends StatefulWidget {
  const MahasiswaPage({super.key});

  @override
  State<MahasiswaPage> createState() => _MahasiswaPageState();
}

class _MahasiswaPageState extends State<MahasiswaPage> {
  final String apiUrl =
      'http://localhost/Praktikum12/backend/mahasiswa.php';

  List<dynamic> mahasiswa = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    ambilData();
  }

  // Mengambil data mahasiswa dari API
  Future<void> ambilData() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final response = await http
          .get(Uri.parse(apiUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw Exception('Gagal mengambil data');
      }

      final data = jsonDecode(response.body);

      if (!mounted) return;

      setState(() {
        mahasiswa = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  // Menampilkan notifikasi
  void notifikasi(String pesan) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  // Menambah dan mengedit data mahasiswa
  Future<void> simpanData(
    Map<String, dynamic> data,
    int? id,
  ) async {
    try {
      final uri = Uri.parse(
        id == null ? apiUrl : '$apiUrl?id=$id',
      );

      final headers = {
        'Content-Type': 'application/json',
      };

      final response = id == null
          ? await http
              .post(
                uri,
                headers: headers,
                body: jsonEncode(data),
              )
              .timeout(const Duration(seconds: 10))
          : await http
              .put(
                uri,
                headers: headers,
                body: jsonEncode(data),
              )
              .timeout(const Duration(seconds: 10));

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        notifikasi('Data berhasil disimpan');

        if (mounted) {
          await ambilData();
        }
      } else {
        final hasil = jsonDecode(response.body);

        notifikasi(
          hasil['error']?.toString() ??
              'Gagal menyimpan data',
        );
      }
    } catch (e) {
      notifikasi('Terjadi kesalahan: $e');
    }
  }

  // Menghapus data mahasiswa
  Future<void> hapusData(int id) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Mahasiswa'),
        content: const Text(
          'Apakah kamu yakin ingin menghapus data ini?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () =>
                Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true || !mounted) return;

    try {
      final response = await http
          .delete(Uri.parse('$apiUrl?id=$id'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 ||
          response.statusCode == 204) {
        notifikasi('Data berhasil dihapus');

        if (mounted) {
          await ambilData();
        }
      } else {
        notifikasi('Gagal menghapus data');
      }
    } catch (e) {
      notifikasi('Terjadi kesalahan: $e');
    }
  }

  // Membuat input formulir
  Widget inputForm(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool angka = false,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: angka
            ? TextInputType.number
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        validator: validator ??
            (value) {
              if (value == null ||
                  value.trim().isEmpty) {
                return '$label wajib diisi';
              }
              return null;
            },
      ),
    );
  }

  // Menampilkan foto mahasiswa dari URL
  Widget fotoMahasiswa(dynamic foto) {
    final url = foto?.toString().trim() ?? '';

    if (url.isEmpty) {
      return const CircleAvatar(
        radius: 30,
        backgroundColor: Color(0xFFD6E4FA),
        child: Icon(
          Icons.person,
          size: 32,
          color: Colors.blueGrey,
        ),
      );
    }

    return ClipOval(
      child: Image.network(
        url,
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const CircleAvatar(
            radius: 30,
            backgroundColor: Color(0xFFD6E4FA),
            child: Icon(
              Icons.person,
              size: 32,
              color: Colors.blueGrey,
            ),
          );
        },
      ),
    );
  }

  // Form tambah dan edit mahasiswa
  Future<void> formMahasiswa(
    [Map<String, dynamic>? data]
  ) async {
    final formKey = GlobalKey<FormState>();

    final nim = TextEditingController(
      text: data?['nim']?.toString() ?? '',
    );

    final nama = TextEditingController(
      text: data?['nama']?.toString() ?? '',
    );

    final prodi = TextEditingController(
      text: data?['prodi']?.toString() ?? '',
    );

    final fakultas = TextEditingController(
      text: data?['fakultas']?.toString() ?? '',
    );

    final angkatan = TextEditingController(
      text: data?['angkatan']?.toString() ?? '',
    );

    final semester = TextEditingController(
      text: data?['semester']?.toString() ?? '',
    );

    final foto = TextEditingController(
      text: data?['foto']?.toString() ?? '',
    );

    final hasil = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          data == null
              ? 'Tambah Mahasiswa'
              : 'Edit Mahasiswa',
        ),
        content: SizedBox(
          width: 450,
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  fotoMahasiswa(foto.text),

                  const SizedBox(height: 20),

                  inputForm(
                    nim,
                    'NIM',
                    Icons.badge_outlined,
                    angka: true,
                  ),

                  inputForm(
                    nama,
                    'Nama Mahasiswa',
                    Icons.person_outline,
                  ),

                  inputForm(
                    prodi,
                    'Program Studi',
                    Icons.school_outlined,
                  ),

                  inputForm(
                    fakultas,
                    'Fakultas',
                    Icons.account_balance_outlined,
                  ),

                  inputForm(
                    angkatan,
                    'Angkatan',
                    Icons.calendar_month_outlined,
                    angka: true,
                    validator: (value) {
                      final tahun = int.tryParse(
                        value?.trim() ?? '',
                      );

                      if (tahun == null ||
                          tahun < 1901 ||
                          tahun > DateTime.now().year) {
                        return 'Angkatan tidak valid';
                      }

                      return null;
                    },
                  ),

                  inputForm(
                    semester,
                    'Semester',
                    Icons.menu_book_outlined,
                    angka: true,
                    validator: (value) {
                      final angka = int.tryParse(
                        value?.trim() ?? '',
                      );

                      if (angka == null ||
                          angka < 1 ||
                          angka > 14) {
                        return 'Semester harus 1-14';
                      }

                      return null;
                    },
                  ),

                  inputForm(
                    foto,
                    'URL Foto',
                    Icons.image_outlined,
                    validator: (value) {
                      final teks = value?.trim() ?? '';

                      if (teks.isEmpty) return null;

                      final uri = Uri.tryParse(teks);

                      if (uri == null ||
                          !uri.hasAuthority ||
                          (uri.scheme != 'http' &&
                              uri.scheme != 'https')) {
                        return 'Masukkan URL foto yang valid';
                      }

                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton.icon(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, {
                  'nim': nim.text.trim(),
                  'nama': nama.text.trim(),
                  'prodi': prodi.text.trim(),
                  'fakultas': fakultas.text.trim(),
                  'angkatan': int.parse(
                    angkatan.text.trim(),
                  ),
                  'semester': int.parse(
                    semester.text.trim(),
                  ),
                  'foto': foto.text.trim().isEmpty
                      ? null
                      : foto.text.trim(),
                });
              }
            },
            icon: const Icon(Icons.save),
            label: const Text('Simpan'),
          ),
        ],
      ),
    );

    // Menunggu animasi dialog selesai sebelum dispose
    await Future.delayed(
      const Duration(milliseconds: 350),
    );

    nim.dispose();
    nama.dispose();
    prodi.dispose();
    fakultas.dispose();
    angkatan.dispose();
    semester.dispose();
    foto.dispose();

    if (hasil != null && mounted) {
      await simpanData(
        hasil,
        data == null
            ? null
            : int.parse(data['id'].toString()),
      );
    }
  }

  // Membuat judul kolom tabel
  DataColumn judulKolom(String judul) {
    return DataColumn(
      label: Text(
        judul,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xFF29466D),
        ),
      ),
    );
  }

  // Menampilkan isi data
  String isiData(dynamic data) {
    if (data == null ||
        data.toString().trim().isEmpty) {
      return '-';
    }

    return data.toString();
  }

  // Membuat tabel mahasiswa
  Widget tabelMahasiswa() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFD6E4FA),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.school,
                    size: 30,
                    color: Color(0xFF405D91),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Daftar Mahasiswa',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Total mahasiswa: ${mahasiswa.length}',
                        style: const TextStyle(
                          fontSize: 15,
                        ),
                      ),
                      const Text(
                        'Data terhubung dengan PHP dan MySQL',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Card(
            color: Colors.white,
            elevation: 2,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: constraints.maxWidth,
                    ),
                    child: DataTable(
                      headingRowColor:
                          WidgetStateProperty.all(
                        const Color(0xFFD6E4FA),
                      ),
                      headingRowHeight: 55,
                      dataRowMinHeight: 80,
                      dataRowMaxHeight: 100,
                      columnSpacing: 25,
                      horizontalMargin: 20,
                      columns: [
                        judulKolom('No'),
                        judulKolom('Foto'),
                        judulKolom('NIM'),
                        judulKolom('Nama Mahasiswa'),
                        judulKolom('Program Studi'),
                        judulKolom('Fakultas'),
                        judulKolom('Angkatan'),
                        judulKolom('Semester'),
                        judulKolom('Aksi'),
                      ],
                      rows: List.generate(
                        mahasiswa.length,
                        (index) {
                          final data =
                              Map<String, dynamic>.from(
                            mahasiswa[index],
                          );

                          return DataRow(
                            cells: [
                              DataCell(
                                Text('${index + 1}'),
                              ),

                              DataCell(
                                fotoMahasiswa(
                                  data['foto'],
                                ),
                              ),

                              DataCell(
                                Text(
                                  isiData(data['nim']),
                                ),
                              ),

                              DataCell(
                                Text(
                                  isiData(data['nama']),
                                  style: const TextStyle(
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),
                              ),

                              DataCell(
                                Text(
                                  isiData(data['prodi']),
                                ),
                              ),

                              DataCell(
                                Text(
                                  isiData(
                                    data['fakultas'],
                                  ),
                                ),
                              ),

                              DataCell(
                                Text(
                                  isiData(
                                    data['angkatan'],
                                  ),
                                ),
                              ),

                              DataCell(
                                Text(
                                  isiData(
                                    data['semester'],
                                  ),
                                ),
                              ),

                              DataCell(
                                Row(
                                  mainAxisSize:
                                      MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'Edit',
                                      icon: const Icon(
                                        Icons.edit,
                                        color: Colors.blue,
                                      ),
                                      onPressed: () =>
                                          formMahasiswa(
                                        data,
                                      ),
                                    ),

                                    IconButton(
                                      tooltip: 'Hapus',
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () =>
                                          hapusData(
                                        int.parse(
                                          data['id']
                                              .toString(),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 90),
        ],
      ),
    );
  }

  // Tampilan utama halaman mahasiswa
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEF4FC),

      appBar: AppBar(
        backgroundColor: const Color(0xFFD6E4FA),
        centerTitle: true,
        title: const Text(
          'Data Mahasiswa',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: ambilData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 60,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 15),
                        Text(
                          error!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 15),
                        FilledButton(
                          onPressed: ambilData,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : mahasiswa.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.people_outline,
                            size: 70,
                            color: Colors.blueGrey,
                          ),
                          SizedBox(height: 15),
                          Text(
                            'Belum ada data mahasiswa',
                          ),
                        ],
                      ),
                    )
                  : tabelMahasiswa(),

      floatingActionButton:
          FloatingActionButton.extended(
        backgroundColor: const Color(0xFFD6E4FA),
        foregroundColor: const Color(0xFF29466D),
        onPressed: () => formMahasiswa(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Mahasiswa'),
      ),
    );
  }
}