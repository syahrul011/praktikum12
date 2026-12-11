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

  Future<void> ambilData() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final response = await http.get(Uri.parse(apiUrl))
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

  void notifikasi(String pesan) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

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
          ? await http.post(
              uri,
              headers: headers,
              body: jsonEncode(data),
            ).timeout(const Duration(seconds: 10))
          : await http.put(
              uri,
              headers: headers,
              body: jsonEncode(data),
            ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 ||
          response.statusCode == 201) {
        notifikasi('Data berhasil disimpan');
        if (mounted) await ambilData();
      } else {
        final hasil = jsonDecode(response.body);
        notifikasi(hasil['error'] ?? 'Gagal menyimpan data');
      }
    } catch (e) {
      notifikasi('Terjadi kesalahan: $e');
    }
  }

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
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true || !mounted) return;

    try {
      final response = await http.delete(
        Uri.parse('$apiUrl?id=$id'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 204) {
        notifikasi('Data berhasil dihapus');
        if (mounted) await ambilData();
      } else {
        notifikasi('Gagal menghapus data');
      }
    } catch (e) {
      notifikasi('Terjadi kesalahan: $e');
    }
  }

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

    final semester = TextEditingController(
      text: data?['semester']?.toString() ?? '',
    );

    final hasil = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          data == null
              ? 'Tambah Mahasiswa'
              : 'Edit Mahasiswa',
        ),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nim,
                  decoration: const InputDecoration(
                    labelText: 'NIM',
                  ),
                  validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? 'NIM wajib diisi'
                          : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: nama,
                  decoration: const InputDecoration(
                    labelText: 'Nama Mahasiswa',
                  ),
                  validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? 'Nama wajib diisi'
                          : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: prodi,
                  decoration: const InputDecoration(
                    labelText: 'Program Studi',
                  ),
                  validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? 'Program studi wajib diisi'
                          : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: semester,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Semester',
                  ),
                  validator: (value) {
                    final angka = int.tryParse(value ?? '');

                    if (angka == null ||
                        angka < 1 ||
                        angka > 14) {
                      return 'Semester harus 1–14';
                    }

                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, {
                  'nim': nim.text.trim(),
                  'nama': nama.text.trim(),
                  'prodi': prodi.text.trim(),
                  'semester': int.parse(semester.text),
                  'foto': data?['foto'],
                });
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    nim.dispose();
    nama.dispose();
    prodi.dispose();
    semester.dispose();

    if (hasil != null && mounted) {
      await simpanData(
        hasil,
        data == null
            ? null
            : int.parse(data['id'].toString()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Mahasiswa'),
        actions: [
          IconButton(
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
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(error!),
                      TextButton(
                        onPressed: ambilData,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : mahasiswa.isEmpty
                  ? const Center(
                      child: Text('Belum ada data mahasiswa'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: mahasiswa.length,
                      itemBuilder: (context, index) {
                        final data = mahasiswa[index];

                        return Card(
                          margin: const EdgeInsets.only(
                            bottom: 12,
                          ),
                          child: ListTile(
                            leading: const CircleAvatar(
                              child: Icon(Icons.person),
                            ),
                            title: Text(
                              data['nama'].toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              'NIM: ${data['nim']}\n'
                              '${data['prodi']}\n'
                              'Semester: ${data['semester']}',
                            ),
                            isThreeLine: true,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.blue,
                                  ),
                                  onPressed: () =>
                                      formMahasiswa(data),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => hapusData(
                                    int.parse(
                                      data['id'].toString(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => formMahasiswa(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Mahasiswa'),
      ),
    );
  }
}