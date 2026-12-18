import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/mahasiswa_controller.dart';
import '../models/mahasiswa.dart';
import 'tambah_mahasiswa.dart';
import 'ubah_mahasiswa.dart';

class MahasiswaView extends StatelessWidget {
  final MahasiswaController controller = Get.put(MahasiswaController());

  MahasiswaView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isDark = controller.isDarkGlow.value;
      final screenWidth = MediaQuery.sizeOf(context).width;
      final isCompactAppBar = screenWidth < 400;

      final appBarBg = isDark ? const Color(0xFF110920) : const Color(0xFFFFFFFF);
      final appBarFg = isDark ? const Color(0xFFF7F4FF) : const Color(0xFF1C1B1F);
      final appBarBorder = isDark
          ? const Color(0xFF7C58C7)
          : const Color(0xFFCAC4D0);

      final primaryText = isDark
          ? const Color(0xFFF7F4FF)
          : const Color(0xFF1C1B1F);
      final secondaryText = isDark
          ? const Color(0xFFDDD2F5)
          : const Color(0xFF36323D);

      final ctaBg = isDark ? const Color(0xFF6D28D9) : const Color(0xFF5B21B6);

      return Scaffold(
        backgroundColor: isDark ? const Color(0xFF090512) : const Color(0xFFFFFFFF),
        appBar: AppBar(
          backgroundColor: appBarBg,
          foregroundColor: appBarFg,
          elevation: 0,
          scrolledUnderElevation: 0,
          shape: Border(bottom: BorderSide(color: appBarBorder, width: 1)),
          title: Text(
            'Data Mahasiswa',
            style: TextStyle(
              color: appBarFg,
              fontWeight: FontWeight.w600,
              fontSize: isCompactAppBar ? 18 : 20,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6.0),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: appBarFg,
                  minimumSize: const Size(48, 44),
                  side: BorderSide(
                    color: isDark
                        ? const Color(0xFF7C58C7)
                        : const Color(0xFF79747E),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: isCompactAppBar ? 10 : 12,
                  ),
                ),
                icon: Icon(
                  isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                  size: 18,
                ),
                label: Text(
                  isCompactAppBar
                      ? (isDark ? 'Putih' : 'Ungu')
                      : (isDark ? 'Tema Putih' : 'Ungu Hitam'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onPressed: controller.toggleTheme,
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: 'Muat ulang data mahasiswa',
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              icon: Icon(Icons.refresh, color: appBarFg),
              onPressed: controller.tangkapDataMahasiswa,
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: DecoratedBox(
          decoration: BoxDecoration(
            color: isDark ? null : const Color(0xFFFFFFFF),
            gradient: isDark
                ? const RadialGradient(
                    center: Alignment(0.0, -0.55),
                    radius: 1.15,
                    colors: [
                      Color(0xFF3B1378),
                      Color(0xFF170930),
                      Color(0xFF090512),
                    ],
                    stops: [0.0, 0.52, 1.0],
                  )
                : null,
          ),
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: _buildBodyState(
                    context: context,
                    isDark: isDark,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 14.0,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF110920)
                        : const Color(0xFFFFFFFF),
                    border: Border(
                      top: BorderSide(color: appBarBorder, width: 1),
                    ),
                  ),
                  child: Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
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
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ctaBg,
                          foregroundColor: const Color(0xFFFFFFFF),
                          minimumSize: const Size(210, 46),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        icon: const Icon(Icons.person_add_alt_1, size: 19),
                        label: const Text(
                          'Tambah Mahasiswa',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        onPressed: () {
                          Get.to(() => TambahMahasiswaView());
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildBodyState({
    required BuildContext context,
    required bool isDark,
    required Color primaryText,
    required Color secondaryText,
  }) {
    if (controller.isLoading.value) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              color: isDark ? const Color(0xFFE9D5FF) : const Color(0xFF5B21B6),
            ),
            const SizedBox(height: 12),
            Text(
              'Memuat data mahasiswa...',
              style: TextStyle(color: primaryText, fontSize: 15),
            ),
          ],
        ),
      );
    }

    if (controller.errorMessage.value.isNotEmpty) {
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
                controller.errorMessage.value,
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
                  side: BorderSide(
                    color: isDark
                        ? const Color(0xFF7C58C7)
                        : const Color(0xFF79747E),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Coba Lagi'),
                onPressed: controller.tangkapDataMahasiswa,
              ),
            ],
          ),
        ),
      );
    }

    if (controller.mahasiswaList.isEmpty) {
      return Center(
        child: Text(
          'Tidak ada data mahasiswa',
          style: TextStyle(color: primaryText, fontSize: 16),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isTablet = width >= 680 && width < 1080;
        final isDesktop = width >= 1080;
        final maxContainerWidth = isDesktop
            ? 1100.0
            : (isTablet ? 900.0 : width);
        final horizontalPad = isDesktop ? 24.0 : (isTablet ? 20.0 : 12.0);
        final useTwoColumns = width >= 680 && controller.mahasiswaList.length > 1;

        final items = controller.mahasiswaList;

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxContainerWidth),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPad,
                vertical: isDesktop ? 20.0 : 12.0,
              ),
              child: useTwoColumns
                  ? _buildResponsiveLayout(
                      items: items,
                      availableWidth:
                          (width < maxContainerWidth ? width : maxContainerWidth) -
                          (horizontalPad * 2),
                      isDark: isDark,
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                    )
                  : Column(
                      children: [
                        for (int i = 0; i < items.length; i++) ...[
                          _buildStudentCard(
                            mahasiswa: items[i],
                            isFeatured: i == 0,
                            isDark: isDark,
                            primaryText: primaryText,
                            secondaryText: secondaryText,
                          ),
                          if (i < items.length - 1) const SizedBox(height: 12),
                        ],
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildResponsiveLayout({
    required List<Mahasiswa> items,
    required double availableWidth,
    required bool isDark,
    required Color primaryText,
    required Color secondaryText,
  }) {
    const gap = 14.0;
    final halfWidth = (availableWidth - gap) / 2;
    final remaining = items.sublist(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildStudentCard(
          mahasiswa: items.first,
          isFeatured: true,
          isDark: isDark,
          primaryText: primaryText,
          secondaryText: secondaryText,
        ),
        if (remaining.isNotEmpty) ...[
          const SizedBox(height: gap),
          Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final m in remaining)
                SizedBox(
                  width: halfWidth,
                  child: _buildStudentCard(
                    mahasiswa: m,
                    isFeatured: false,
                    isDark: isDark,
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

  Widget _buildStudentCard({
    required Mahasiswa mahasiswa,
    required bool isFeatured,
    required bool isDark,
    required Color primaryText,
    required Color secondaryText,
  }) {
    final cardBg = isDark ? const Color(0xFF160D29) : const Color(0xFFF7F2FA);
    final borderColor = isDark
        ? const Color(0xFF7C58C7)
        : const Color(0xFF79747E);
    final avatarBg = isDark ? const Color(0xFF2B1854) : const Color(0xFFEADDFF);
    final avatarFg = isDark ? const Color(0xFFF7F4FF) : const Color(0xFF381E72);
    final editIconColor = isDark
        ? const Color(0xFFE9D5FF)
        : const Color(0xFF36323D);
    final deleteIconColor = isDark
        ? const Color(0xFFFECDD3)
        : const Color(0xFFB3261E);

    final hasPhoto =
        mahasiswa.photo != null && mahasiswa.photo!.trim().isNotEmpty;

    return Container(
      padding: EdgeInsets.all(isFeatured ? 18.0 : 15.0),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: borderColor,
          width: isFeatured ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: isFeatured ? 56 : 50,
            height: isFeatured ? 56 : 50,
            decoration: BoxDecoration(
              color: avatarBg,
              shape: BoxShape.circle,
              border: Border.all(color: borderColor, width: 1),
            ),
            clipBehavior: Clip.antiAlias,
            child: hasPhoto
                ? Image.network(
                    mahasiswa.photo!,
                    width: isFeatured ? 56 : 50,
                    height: isFeatured ? 56 : 50,
                    fit: BoxFit.cover,
                    semanticLabel: 'Foto ${mahasiswa.nama}',
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Icons.school,
                      color: avatarFg,
                      size: isFeatured ? 28 : 24,
                    ),
                  )
                : Icon(
                    Icons.school,
                    color: avatarFg,
                    size: isFeatured ? 28 : 24,
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mahasiswa.nama,
                  style: TextStyle(
                    color: primaryText,
                    fontWeight: FontWeight.w700,
                    fontSize: isFeatured ? 18 : 16.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'NPM: ${mahasiswa.npm}',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Email: ${mahasiswa.email}',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Ubah data ${mahasiswa.nama}',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: Icon(Icons.edit_outlined, color: editIconColor),
            onPressed: () {
              Get.to(() => EditMahasiswaView(mahasiswa: mahasiswa));
            },
          ),
          IconButton(
            tooltip: 'Hapus data ${mahasiswa.nama}',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: Icon(Icons.delete_outline, color: deleteIconColor),
            onPressed: () {
              if (mahasiswa.id != null) {
                controller.hapusMahasiswa(mahasiswa.id!);
              }
            },
          ),
        ],
      ),
    );
  }
}
