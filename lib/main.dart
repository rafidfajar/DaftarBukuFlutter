import 'package:flutter/material.dart';
import 'models/buku.dart';
import 'database_helper.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CRUD Data Buku',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const BukuPage(),
    );
  }
}

class BukuPage extends StatefulWidget {
  const BukuPage({super.key});

  @override
  State<BukuPage> createState() => _BukuPageState();
}

class _BukuPageState extends State<BukuPage> {
  List<Buku> daftarBuku = [];

  final judulController = TextEditingController();
  final penulisController = TextEditingController();
  final tahunController = TextEditingController();

  @override
  void initState() {
    super.initState();
    tampilBuku();
  }

  @override
  void dispose() {
    judulController.dispose();
    penulisController.dispose();
    tahunController.dispose();
    super.dispose();
  }

  // READ TABEL
  Future<void> tampilBuku() async {
    final data = await DatabaseHelper.instance.getBuku();

    if (!mounted) return;

    setState(() {
      daftarBuku = data;
    });
  }

  // RESET FORM
  void resetForm() {
    judulController.clear();
    penulisController.clear();
    tahunController.clear();
  }

  // FORM TAMBAH DAN EDIT
  void formBuku({Buku? buku}) {
    resetForm();

    if (buku != null) {
      judulController.text = buku.judul;
      penulisController.text = buku.penulis;
      tahunController.text = buku.tahunTerbit.toString();
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(buku == null ? 'Tambah Buku' : 'Edit Buku'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: judulController,
                  decoration: const InputDecoration(
                    labelText: 'Judul Buku',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: penulisController,
                  decoration: const InputDecoration(
                    labelText: 'Penulis',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: tahunController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Tahun Terbit',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                resetForm();
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (judulController.text.isEmpty ||
                    penulisController.text.isEmpty ||
                    tahunController.text.isEmpty) {
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    const SnackBar(content: Text('Semua data wajib diisi')),
                  );
                  return;
                }

                final tahun = int.tryParse(tahunController.text);

                if (tahun == null) {
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    const SnackBar(
                      content: Text('Tahun harus berupa angka yang valid'),
                    ),
                  );
                  return;
                }

                final dataBuku = Buku(
                  id: buku?.id,
                  judul: judulController.text,
                  penulis: penulisController.text,
                  tahunTerbit: tahun,
                );

                if (buku == null) {
                  // CREATE
                  await DatabaseHelper.instance.insertBuku(dataBuku);
                } else {
                  // UPDATE
                  await DatabaseHelper.instance.updateBuku(dataBuku);
                }

                if (!mounted) return;

                Navigator.pop(context);
                resetForm();
                tampilBuku();
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  // DELETE
  void hapusBuku(Buku buku) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Buku'),
          content: Text('Apakah Anda yakin ingin menghapus "${buku.judul}"?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                await DatabaseHelper.instance.deleteBuku(buku.id!);

                if (!mounted) return;

                Navigator.pop(context);
                tampilBuku();
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Data Buku',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue,
      ),

      body: daftarBuku.isEmpty
          ? const Center(child: Text('Belum ada data buku'))
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: daftarBuku.length,
              itemBuilder: (context, index) {
                final buku = daftarBuku[index];

                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.menu_book)),
                    title: Text(
                      buku.judul,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Penulis: ${buku.penulis}\n'
                      'Tahun: ${buku.tahunTerbit}\n',
                    ),
                    isThreeLine: true,
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          formBuku(buku: buku);
                        } else if (value == 'hapus') {
                          hapusBuku(buku);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'edit', child: Text('Edit')),
                        const PopupMenuItem(
                          value: 'hapus',
                          child: Text('Hapus'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          formBuku();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
