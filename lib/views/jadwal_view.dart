import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/jadwal.dart';
import '../controllers/jadwal_controller.dart';

class JadwalPage extends StatefulWidget {
  const JadwalPage({super.key});

  @override
  State<JadwalPage> createState() => _JadwalPageState();
}

class _JadwalPageState extends State<JadwalPage> {
  final JadwalService _service = JadwalService();
  List<Jadwal> _jadwalList = [];

  @override
  void initState() {
    super.initState();
    _fetchJadwal();
  }

  Future<void> _fetchJadwal() async {
    List<Jadwal> jadwalList = await _service.getJadwal();
    if (mounted) {
      setState(() {
        _jadwalList = jadwalList;
      });
    }
  }

  // Tugas Mandiri Pertemuan 4: Cetak Laporan PDF Jadwal Kuliah
  Future<void> generatePdf(List<Jadwal> jadwals) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            children: [
              pw.Text(
                'Laporan Jadwal Kuliah',
                style: const pw.TextStyle(fontSize: 24),
              ),
              pw.SizedBox(height: 20),
              pw.TableHelper.fromTextArray(
                headers: ['Nama Mata Kuliah', 'Tanggal', 'Jam', 'Ruangan'],
                data: jadwals.map((jadwal) {
                  return [
                    jadwal.namaMatakuliah,
                    jadwal.tanggal,
                    jadwal.jam,
                    jadwal.ruangan,
                  ];
                }).toList(),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  void _showForm(BuildContext context, {Jadwal? jadwal}) {
    final isEdit = jadwal != null;

    final String namaMatakuliah = isEdit ? jadwal.namaMatakuliah : '';
    final String tanggal = isEdit ? jadwal.tanggal : '';
    final String jam = isEdit ? jadwal.jam : '';
    final String ruangan = isEdit ? jadwal.ruangan : '';

    final namaMatakuliahController = TextEditingController(
      text: namaMatakuliah,
    );
    final tanggalController = TextEditingController(text: tanggal);
    final jamController = TextEditingController(text: jam);
    final ruanganController = TextEditingController(text: ruangan);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16.0,
            right: 16.0,
            top: 16.0,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16.0,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaMatakuliahController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Mata Kuliah',
                  ),
                ),
                TextField(
                  controller: tanggalController,
                  decoration: const InputDecoration(
                    labelText: 'Tanggal (YYYY-MM-DD)',
                  ),
                ),
                TextField(
                  controller: jamController,
                  decoration: const InputDecoration(labelText: 'Jam'),
                ),
                TextField(
                  controller: ruanganController,
                  decoration: const InputDecoration(labelText: 'Ruangan'),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  child: Text(isEdit ? 'Update' : 'Simpan'),
                  onPressed: () {
                    final newJadwal = Jadwal(
                      id: isEdit ? jadwal.id : null,
                      namaMatakuliah: namaMatakuliahController.text,
                      tanggal: tanggalController.text,
                      jam: jamController.text,
                      ruangan: ruanganController.text,
                    );

                    if (isEdit) {
                      _service.updateJadwal(jadwal.id!, newJadwal).then((_) {
                        _fetchJadwal();
                        if (sheetContext.mounted) {
                          Navigator.pop(sheetContext);
                        }
                      });
                    } else {
                      _service.createJadwal(newJadwal).then((_) {
                        _fetchJadwal();
                        if (sheetContext.mounted) {
                          Navigator.pop(sheetContext);
                        }
                      });
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _deleteJadwal(int id) {
    _service.deleteJadwal(id).then((_) {
      _fetchJadwal();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            tooltip: 'Cetak PDF Jadwal',
            onPressed: () async {
              await generatePdf(_jadwalList);
            },
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: _jadwalList.length,
        itemBuilder: (context, index) {
          final jadwal = _jadwalList[index];
          return ListTile(
            title: Text(jadwal.namaMatakuliah),
            subtitle: Text(
              '${jadwal.tanggal} - ${jadwal.jam} (${jadwal.ruangan})',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _showForm(context, jadwal: jadwal),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _deleteJadwal(jadwal.id!),
                ),
              ],
            ),
            onTap: () => _showForm(context, jadwal: jadwal),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showForm(context),
      ),
    );
  }
}
