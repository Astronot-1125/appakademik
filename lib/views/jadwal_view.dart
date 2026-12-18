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
  bool _isLoading = true;
  String _errorMessage = '';
  bool _isDarkGlow = false;

  @override
  void initState() {
    super.initState();
    _fetchJadwal();
  }

  void _toggleTheme() {
    setState(() {
      _isDarkGlow = !_isDarkGlow;
    });
  }

  Future<void> _fetchJadwal() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      final jadwalList = await _service.getJadwal();
      if (mounted) {
        setState(() {
          _jadwalList = jadwalList;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Gagal memuat jadwal kuliah dari server.';
          _isLoading = false;
        });
      }
    }
  }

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

  InputDecoration _sheetInputDecoration(String label, bool isDark) {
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

  void _showForm(BuildContext context, {Jadwal? jadwal}) {
    final isEdit = jadwal != null;

    final namaMatakuliahController = TextEditingController(
      text: isEdit ? jadwal.namaMatakuliah : '',
    );
    final tanggalController = TextEditingController(
      text: isEdit ? jadwal.tanggal : '',
    );
    final jamController = TextEditingController(
      text: isEdit ? jadwal.jam : '',
    );
    final ruanganController = TextEditingController(
      text: isEdit ? jadwal.ruangan : '',
    );

    final isDark = _isDarkGlow;
    final sheetBg = isDark ? const Color(0xFF180E2E) : const Color(0xFFFFFFFF);
    final textColor = isDark
        ? const Color(0xFFF7F4FF)
        : const Color(0xFF1C1B1F);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: sheetBg,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        side: BorderSide(
          color: isDark ? const Color(0xFF8B5CF6) : const Color(0xFF79747E),
        ),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16.0,
            right: 16.0,
            top: 20.0,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20.0,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isEdit ? 'Ubah Jadwal Kuliah' : 'Tambah Jadwal Kuliah',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: namaMatakuliahController,
                  style: TextStyle(color: textColor),
                  decoration: _sheetInputDecoration('Nama Mata Kuliah', isDark),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: tanggalController,
                  style: TextStyle(color: textColor),
                  decoration: _sheetInputDecoration(
                    'Tanggal (YYYY-MM-DD)',
                    isDark,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: jamController,
                  style: TextStyle(color: textColor),
                  decoration: _sheetInputDecoration('Jam', isDark),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ruanganController,
                  style: TextStyle(color: textColor),
                  decoration: _sheetInputDecoration('Ruangan', isDark),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark
                        ? const Color(0xFF6D28D9)
                        : const Color(0xFF5B21B6),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(isEdit ? 'Simpan Perubahan' : 'Simpan Jadwal'),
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
    final isDark = _isDarkGlow;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 400;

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
          'Jadwal',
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
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Cetak PDF Jadwal',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: Icon(Icons.print, color: appBarFg),
            onPressed: () async {
              await generatePdf(_jadwalList);
            },
          ),
          const SizedBox(width: 6),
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
            child: _buildJadwalBody(
              isDark: isDark,
              borderColor: borderColor,
              primaryText: primaryText,
              secondaryText: secondaryText,
            ),
          ),
        ),
      ),
      floatingActionButton: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: isDark
              ? const [
                  BoxShadow(
                    color: Color(0x598B5CF6),
                    blurRadius: 16,
                    offset: Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: FloatingActionButton(
          tooltip: 'Tambah Jadwal Kuliah',
          backgroundColor: isDark
              ? const Color(0xFF6D28D9)
              : const Color(0xFF5B21B6),
          foregroundColor: Colors.white,
          elevation: isDark ? 0 : 3,
          onPressed: () => _showForm(context),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildJadwalBody({
    required bool isDark,
    required Color borderColor,
    required Color primaryText,
    required Color secondaryText,
  }) {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              color: isDark ? const Color(0xFFE9D5FF) : const Color(0xFF5B21B6),
            ),
            const SizedBox(height: 12),
            Text(
              'Memuat jadwal kuliah...',
              style: TextStyle(color: primaryText, fontSize: 15),
            ),
          ],
        ),
      );
    }

    if (_errorMessage.isNotEmpty) {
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
                _errorMessage,
                textAlign: TextAlign.center,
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
                onPressed: _fetchJadwal,
              ),
            ],
          ),
        ),
      );
    }

    if (_jadwalList.isEmpty) {
      return Center(
        child: Text(
          'Belum ada jadwal kuliah',
          style: TextStyle(color: primaryText, fontSize: 16),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isTablet = width >= 680 && width < 1080;
        final isDesktop = width >= 1080;
        final maxW = isDesktop ? 1100.0 : (isTablet ? 900.0 : width);
        final hPad = isDesktop ? 24.0 : (isTablet ? 20.0 : 12.0);
        final useTwoCols = width >= 680 && _jadwalList.length > 1;
        final innerW = (width < maxW ? width : maxW) - (hPad * 2);

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxW),
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: hPad,
                right: hPad,
                top: isDesktop ? 20.0 : 12.0,
                bottom: 84.0,
              ),
              child: useTwoCols
                  ? _buildTwoColumnSchedules(
                      items: _jadwalList,
                      availableWidth: innerW,
                      isDark: isDark,
                      borderColor: borderColor,
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                    )
                  : Column(
                      children: [
                        for (int i = 0; i < _jadwalList.length; i++) ...[
                          _buildScheduleCard(
                            jadwal: _jadwalList[i],
                            isFeatured: i == 0,
                            isDark: isDark,
                            borderColor: borderColor,
                            primaryText: primaryText,
                            secondaryText: secondaryText,
                          ),
                          if (i < _jadwalList.length - 1)
                            const SizedBox(height: 12),
                        ],
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTwoColumnSchedules({
    required List<Jadwal> items,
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
        _buildScheduleCard(
          jadwal: items.first,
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
              for (final j in rest)
                SizedBox(
                  width: halfW,
                  child: _buildScheduleCard(
                    jadwal: j,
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

  Widget _buildScheduleCard({
    required Jadwal jadwal,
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

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: borderColor,
          width: isFeatured ? 1.5 : 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showForm(context, jadwal: jadwal),
        child: Padding(
          padding: EdgeInsets.all(isFeatured ? 18.0 : 14.0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      jadwal.namaMatakuliah,
                      style: TextStyle(
                        color: primaryText,
                        fontWeight: FontWeight.w700,
                        fontSize: isFeatured ? 17.5 : 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${jadwal.tanggal} | ${jadwal.jam} (${jadwal.ruangan})',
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
                tooltip: 'Ubah jadwal ${jadwal.namaMatakuliah}',
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: Icon(Icons.edit_outlined, color: editColor),
                onPressed: () => _showForm(context, jadwal: jadwal),
              ),
              IconButton(
                tooltip: 'Hapus jadwal ${jadwal.namaMatakuliah}',
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: Icon(Icons.delete_outline, color: deleteColor),
                onPressed: () => _deleteJadwal(jadwal.id!),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
