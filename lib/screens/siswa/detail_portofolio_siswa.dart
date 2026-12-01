import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'portofolio_data.dart';

class DetailPortofolioSiswa extends StatelessWidget {
  final PortofolioItem portofolio;

  const DetailPortofolioSiswa({
    super.key,
    required this.portofolio,
  });

  static const Color primaryBlue = Color(0xFF356DA8);
  static const Color navyDark = Color(0xFF0F295C);

  @override
  Widget build(BuildContext context) {
    final dataStore = PortofolioDataStore();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Detail Portofolio',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: const [],
      ),
      body: ValueListenableBuilder<List<PortofolioItem>>(
        valueListenable: dataStore.portofolioList,
        builder: (context, items, _) {
          final liveItem = items.firstWhere(
            (e) => e.id == portofolio.id,
            orElse: () => portofolio,
          );

          final peranText = liveItem.peran.trim();
          final skillsList = liveItem.skills
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList();
          final int? ratingVal = liveItem.rating;
          final String catatanText = (liveItem.catatan ?? '').trim();

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                      width: 1.4,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // BANNER GAMBAR / SERTIFIKAT
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          height: 195,
                          width: double.infinity,
                          color: const Color(0xFFE2E8F0),
                          child: liveItem.imageBytes != null
                              ? Image.memory(
                                  liveItem.imageBytes!,
                                  fit: BoxFit.cover,
                                )
                              : (liveItem.imageUrl != null
                                  ? Image.network(
                                      liveItem.imageUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              const Center(
                                        child: Icon(
                                          Icons.image_outlined,
                                          size: 48,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    )
                                  : const Center(
                                      child: Icon(
                                        Icons.image_outlined,
                                        size: 48,
                                        color: Colors.grey,
                                      ),
                                    )),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // JUDUL PORTOFOLIO
                      Text(
                        liveItem.judul,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: navyDark,
                        ),
                      ),

                      const SizedBox(height: 6),

                      // KATEGORI & WAKTU UNGGAH
                      Text(
                        '${liveItem.kategori}  •  ${liveItem.tanggalUnggah.isNotEmpty ? liveItem.tanggalUnggah : liveItem.tanggal}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: primaryBlue,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // DESKRIPSI
                      const Text(
                        'Deskripsi',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: primaryBlue,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        liveItem.deskripsi.isNotEmpty
                            ? liveItem.deskripsi
                            : '-',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF334155),
                          height: 1.45,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // PERAN SAYA (SELALU TAMPIL)
                      const Text(
                        'Peran',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: primaryBlue,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        peranText.isNotEmpty ? peranText : 'Belum dicantumkan',
                        style: TextStyle(
                          fontSize: 13,
                          color: peranText.isNotEmpty
                              ? const Color(0xFF334155)
                              : const Color(0xFF94A3B8),
                          height: 1.4,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // SKILL YANG TERLIBAT (SELALU TAMPIL)
                      const Text(
                        'Skill yang Terlibat',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: primaryBlue,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (skillsList.isNotEmpty)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: skillsList.map((skill) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFFBFDBFE),
                                ),
                              ),
                              child: Text(
                                skill,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1E3A8A),
                                ),
                              ),
                            );
                          }).toList(),
                        )
                      else
                        const Text(
                          'Belum dicantumkan',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF94A3B8),
                          ),
                        ),

                      const SizedBox(height: 16),

                      // LINK PENDUKUNG
                      const Text(
                        'Link Pendukung',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: primaryBlue,
                        ),
                      ),
                      const SizedBox(height: 6),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          Clipboard.setData(
                            ClipboardData(text: liveItem.link),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                                  Text('Tautan berhasil disalin ke clipboard!'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border:
                                Border.all(color: const Color(0xFFCBD5E1)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  liveItem.link.isNotEmpty
                                      ? liveItem.link
                                      : '-',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: primaryBlue,
                                    decoration: TextDecoration.underline,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.copy_rounded,
                                size: 16,
                                color: primaryBlue,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: Color(0xFFE2E8F0),
                      ),
                      const SizedBox(height: 18),

                      // HASIL PENILAIAN GURU (READ-ONLY UNTUK SISWA, TANPA CARD DI DALAM CARD)
                      const Text(
                        'Hasil Penilaian Guru',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: navyDark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (ratingVal != null) ...[
                        Row(
                          children: [
                            ...List.generate(5, (idx) {
                              final filled = (idx + 1) <= ratingVal;
                              return Padding(
                                padding: const EdgeInsets.only(right: 2),
                                child: Icon(
                                  Icons.star_rounded,
                                  size: 26,
                                  color: filled
                                      ? const Color(0xFF4A85E8)
                                      : const Color(0xFFCBD5E1),
                                ),
                              );
                            }),
                            const SizedBox(width: 8),
                            Text(
                              '$ratingVal / 5',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: navyDark,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCE8FA),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  PortofolioItem.getRatingLabel(ratingVal),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1E3A8A),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (catatanText.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          const Text(
                            'Catatan Guru:',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF475569),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            catatanText,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF334155),
                              height: 1.45,
                            ),
                          ),
                        ],
                      ] else if (catatanText.isNotEmpty) ...[
                        Text(
                          catatanText,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF334155),
                            height: 1.45,
                          ),
                        ),
                      ] else ...[
                        const Text(
                          'Belum ada penilaian dari guru.',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],

                      const SizedBox(height: 22),

                      // STATUS BADGE DI BAGIAN BAWAH
                      _buildStatusBadge(liveItem.status),

                      // INFORMASI WAKTU VERIFIKASI (JIKA SUDAH DIVERIFIKASI GURU)
                      if (liveItem.tanggalVerifikasi != null &&
                          liveItem.tanggalVerifikasi!.isNotEmpty &&
                          liveItem.status != 'Menunggu') ...[
                        const SizedBox(height: 10),
                        Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                liveItem.status == 'Disetujui'
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.highlight_off_rounded,
                                size: 14,
                                color: liveItem.status == 'Disetujui'
                                    ? const Color(0xFF16A34A)
                                    : const Color(0xFFDC2626),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'Diverifikasi oleh Guru: ${liveItem.tanggalVerifikasi}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: liveItem.status == 'Disetujui'
                                      ? const Color(0xFF16A34A)
                                      : const Color(0xFFDC2626),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color textColor;
    String label;

    if (status.toLowerCase().contains('menunggu')) {
      bg = const Color(0xFFFEF3C7);
      textColor = const Color(0xFFD97706);
      label = 'Menunggu Verifikasi';
    } else if (status.toLowerCase().contains('tolak')) {
      bg = const Color(0xFFFEE2E2);
      textColor = const Color(0xFFDC2626);
      label = 'Ditolak';
    } else {
      bg = const Color(0xFFDCFCE7);
      textColor = const Color(0xFF16A34A);
      label = 'Disetujui';
    }

    return Container(
      width: double.infinity,
      height: 42,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
