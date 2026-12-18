import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../controllers/matakuliah_controller.dart';
import '../models/mata_kuliah.dart';

class MatakuliahView extends StatefulWidget {
  const MatakuliahView({super.key});

  @override
  State<MatakuliahView> createState() => _MataKuliahListState();
}

class _MataKuliahListState extends State<MatakuliahView> {
  late Future<List<MataKuliah>> futureMataKuliah;
  bool _isDarkGlow = false;

  @override
  void initState() {
    super.initState();
    futureMataKuliah = ApiService().fetchMataKuliah();
  }

  void _toggleTheme() {
    setState(() {
      _isDarkGlow = !_isDarkGlow;
    });
  }

  void _reloadData() {
    setState(() {
      futureMataKuliah = ApiService().fetchMataKuliah();
    });
  }

  Future<void> generatePdf(List<MataKuliah> mataKuliahs) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            children: [
              pw.Text(
                'Laporan Mata Kuliah',
                style: const pw.TextStyle(fontSize: 24),
              ),
              pw.SizedBox(height: 20),
              pw.TableHelper.fromTextArray(
                headers: ['Kode', 'Mata Kuliah', 'SKS', 'Semester'],
                data: mataKuliahs.map((mataKuliah) {
                  return [
                    mataKuliah.kode,
                    mataKuliah.matakuliah,
                    mataKuliah.sks.toString(),
                    mataKuliah.semester.toString(),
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

  InputDecoration _dialogInputDecoration(String label, bool isDark) {
    final borderColor = isDark
        ? const Color(0xFF8B5CF6)
        : const Color(0xFF79747E);
    final labelColor = isDark
        ? const Color(0xFFE2D6FA)
        : const Color(0xFF36323D);
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: labelColor),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: borderColor, width: 2),
      ),
    );
  }

  Future<void> _showForm(BuildContext context, {MataKuliah? mataKuliah}) {
    final kodeController = TextEditingController(text: mataKuliah?.kode);
    final matakuliahController = TextEditingController(
      text: mataKuliah?.matakuliah,
    );
    final sksController = TextEditingController(
      text: mataKuliah != null ? mataKuliah.sks.toString() : '',
    );
    final semesterController = TextEditingController(
      text: mataKuliah != null ? mataKuliah.semester.toString() : '',
    );
    final isDark = _isDarkGlow;
    final dialogBg = isDark ? const Color(0xFF180E2E) : const Color(0xFFFFFFFF);
    final textColor = isDark
        ? const Color(0xFFF7F4FF)
        : const Color(0xFF1C1B1F);

    return showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: dialogBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isDark ? const Color(0xFF8B5CF6) : const Color(0xFF79747E),
            ),
          ),
          title: Text(
            mataKuliah == null ? 'Tambah Mata Kuliah' : 'Ubah Mata Kuliah',
            style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: kodeController,
                  style: TextStyle(color: textColor),
                  decoration: _dialogInputDecoration('Kode', isDark),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: matakuliahController,
                  style: TextStyle(color: textColor),
                  decoration: _dialogInputDecoration(
                    'Nama Mata Kuliah',
                    isDark,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: sksController,
                  style: TextStyle(color: textColor),
                  decoration: _dialogInputDecoration('SKS', isDark),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: semesterController,
                  style: TextStyle(color: textColor),
                  decoration: _dialogInputDecoration('Semester', isDark),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: textColor,
                minimumSize: const Size(72, 44),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark
                    ? const Color(0xFF6D28D9)
                    : const Color(0xFF5B21B6),
                foregroundColor: Colors.white,
                minimumSize: const Size(88, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                final sksVal = int.tryParse(sksController.text.trim()) ?? 0;
                final semVal =
                    int.tryParse(semesterController.text.trim()) ?? 0;
                if (mataKuliah == null) {
                  ApiService()
                      .createMataKuliah(
                        MataKuliah(
                          id: 0,
                          kode: kodeController.text,
                          matakuliah: matakuliahController.text,
                          sks: sksVal,
                          semester: semVal,
                        ),
                      )
                      .then((_) {
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop();
                        }
                        _reloadData();
                      });
                } else {
                  ApiService()
                      .updateMataKuliah(
                        mataKuliah.id,
                        MataKuliah(
                          id: mataKuliah.id,
                          kode: kodeController.text,
                          matakuliah: matakuliahController.text,
                          sks: sksVal,
                          semester: semVal,
                        ),
                      )
                      .then((_) {
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop();
                        }
                        _reloadData();
                      });
                }
              },
              child: Text(mataKuliah == null ? 'Tambah' : 'Ubah'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteMataKuliah(int id) async {
    await ApiService().deleteMataKuliah(id);
    _reloadData();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _isDarkGlow;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 430;

    final appBarBg = isDark ? const Color(0xFF110920) : const Color(0xFFFFFFFF);
    final appBarFg = isDark ? const Color(0xFFF7F4FF) : const Color(0xFF1C1B1F);
    final borderColor = isDark
        ? const Color(0xFF8B5CF6)
        : const Color(0xFF79747E);
    final primaryText = isDark
        ? const Color(0xFFF7F4FF)
        : const Color(0xFF1C1B1F);
    final secondaryText = isDark
        ? const Color(0xFFE2D6FA)
        : const Color(0xFF36323D);

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF090512)
          : const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: appBarBg,
        foregroundColor: appBarFg,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: Border(bottom: BorderSide(color: borderColor, width: 1)),
        title: Text(
          'Mata Kuliah',
          style: TextStyle(
            color: appBarFg,
            fontWeight: FontWeight.w600,
            fontSize: isCompact ? 18 : 20,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6.0),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: appBarFg,
                minimumSize: const Size(48, 44),
                side: BorderSide(color: borderColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: EdgeInsets.symmetric(horizontal: isCompact ? 8 : 12),
              ),
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                size: 18,
              ),
              label: Text(
                isCompact
                    ? (isDark ? 'Putih' : 'Ungu')
                    : (isDark ? 'Tema Putih' : 'Ungu Hitam'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: _toggleTheme,
            ),
          ),
          IconButton(
            tooltip: 'Tambah Mata Kuliah',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: Icon(Icons.add, color: appBarFg),
            onPressed: () => _showForm(context),
          ),
          IconButton(
            tooltip: 'Cetak PDF Mata Kuliah',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: Icon(Icons.print, color: appBarFg),
            onPressed: () async {
              List<MataKuliah> mataKuliahs = await futureMataKuliah;
              await generatePdf(mataKuliahs);
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(
          color: isDark ? null : const Color(0xFFFFFFFF),
          gradient: isDark
              ? const RadialGradient(
                  center: Alignment(0.0, -0.50),
                  radius: 1.2,
                  colors: [
                    Color(0xFF4C1D95),
                    Color(0xFF1B0A38),
                    Color(0xFF090512),
                  ],
                  stops: [0.0, 0.55, 1.0],
                )
              : null,
        ),
        child: SafeArea(
          child: SizedBox.expand(
            child: FutureBuilder<List<MataKuliah>>(
              future: futureMataKuliah,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(
                          color: isDark
                              ? const Color(0xFFE9D5FF)
                              : const Color(0xFF5B21B6),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Memuat mata kuliah...',
                          style: TextStyle(color: primaryText, fontSize: 15),
                        ),
                      ],
                    ),
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 42,
                            color: isDark
                                ? const Color(0xFFFECDD3)
                                : const Color(0xFFB3261E),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Gagal memuat daftar mata kuliah.',
                            style: TextStyle(
                              color: primaryText,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: primaryText,
                              minimumSize: const Size(140, 44),
                              side: BorderSide(color: borderColor),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            icon: const Icon(Icons.refresh, size: 18),
                            label: const Text('Coba Lagi'),
                            onPressed: _reloadData,
                          ),
                        ],
                      ),
                    ),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Text(
                      'Belum ada data mata kuliah',
                      style: TextStyle(color: primaryText, fontSize: 16),
                    ),
                  );
                }

                final mataKuliahs = snapshot.data!;
                return LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final isTablet = width >= 680 && width < 1080;
                    final isDesktop = width >= 1080;
                    final maxW = isDesktop
                        ? 1100.0
                        : (isTablet ? 900.0 : width);
                    final hPad = isDesktop ? 24.0 : (isTablet ? 20.0 : 12.0);
                    final useTwoCols = width >= 680 && mataKuliahs.length > 1;
                    final innerW =
                        (width < maxW ? width : maxW) - (hPad * 2);

                    return Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxW),
                        child: SingleChildScrollView(
                          padding: EdgeInsets.symmetric(
                            horizontal: hPad,
                            vertical: isDesktop ? 20.0 : 12.0,
                          ),
                          child: useTwoCols
                              ? _buildTwoColumnCourses(
                                  items: mataKuliahs,
                                  availableWidth: innerW,
                                  isDark: isDark,
                                  borderColor: borderColor,
                                  primaryText: primaryText,
                                  secondaryText: secondaryText,
                                )
                              : Column(
                                  children: [
                                    for (
                                      int i = 0;
                                      i < mataKuliahs.length;
                                      i++
                                    ) ...[
                                      _buildCourseCard(
                                        mk: mataKuliahs[i],
                                        isFeatured: i == 0,
                                        isDark: isDark,
                                        borderColor: borderColor,
                                        primaryText: primaryText,
                                        secondaryText: secondaryText,
                                      ),
                                      if (i < mataKuliahs.length - 1)
                                        const SizedBox(height: 12),
                                    ],
                                  ],
                                ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTwoColumnCourses({
    required List<MataKuliah> items,
    required double availableWidth,
    required bool isDark,
    required Color borderColor,
    required Color primaryText,
    required Color secondaryText,
  }) {
    const gap = 14.0;
    final halfW = (availableWidth - gap) / 2;
    final rest = items.sublist(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildCourseCard(
          mk: items.first,
          isFeatured: true,
          isDark: isDark,
          borderColor: borderColor,
          primaryText: primaryText,
          secondaryText: secondaryText,
        ),
        if (rest.isNotEmpty) ...[
          const SizedBox(height: gap),
          Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final mk in rest)
                SizedBox(
                  width: halfW,
                  child: _buildCourseCard(
                    mk: mk,
                    isFeatured: false,
                    isDark: isDark,
                    borderColor: borderColor,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildCourseCard({
    required MataKuliah mk,
    required bool isFeatured,
    required bool isDark,
    required Color borderColor,
    required Color primaryText,
    required Color secondaryText,
  }) {
    final cardBg = isDark ? const Color(0xFF180E2E) : const Color(0xFFF7F2FA);
    final editColor = isDark
        ? const Color(0xFFE9D5FF)
        : const Color(0xFF36323D);
    final deleteColor = isDark
        ? const Color(0xFFFECDD3)
        : const Color(0xFFB3261E);

    return Container(
      padding: EdgeInsets.all(isFeatured ? 18.0 : 14.0),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: borderColor,
          width: isFeatured ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mk.matakuliah,
                  style: TextStyle(
                    color: primaryText,
                    fontWeight: FontWeight.w700,
                    fontSize: isFeatured ? 17.5 : 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kode: ${mk.kode} | SKS: ${mk.sks} | Semester: ${mk.semester}',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Ubah ${mk.matakuliah}',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: Icon(Icons.edit_outlined, color: editColor),
            onPressed: () => _showForm(context, mataKuliah: mk),
          ),
          IconButton(
            tooltip: 'Hapus ${mk.matakuliah}',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: Icon(Icons.delete_outline, color: deleteColor),
            onPressed: () => _deleteMataKuliah(mk.id),
          ),
        ],
      ),
    );
  }
}
