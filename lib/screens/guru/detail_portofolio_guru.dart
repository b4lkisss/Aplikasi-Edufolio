import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../siswa/portofolio_data.dart';
import 'penilaian_portofolio_guru.dart';

class DetailPortofolioGuru extends StatefulWidget {
  final Map<String, dynamic> portofolio;

  const DetailPortofolioGuru({
    super.key,
    required this.portofolio,
  });

  @override
  State<DetailPortofolioGuru> createState() => _DetailPortofolioGuruState();
}

class _DetailPortofolioGuruState extends State<DetailPortofolioGuru> {
  final Color primaryBlue = const Color(0xFF254BD1);
  final Color successGreen = const Color(0xFF16A34A);
  final Color dangerRed = const Color(0xFFDC2626);

  String? currentStatus;
  int? currentRating;
  String? currentNote;

  @override
  void initState() {
    super.initState();
    currentStatus = widget.portofolio['status'] ?? 'Menunggu';
    currentRating = PortofolioItem.normalizeRating(
      widget.portofolio['rating'] ?? widget.portofolio['nilai'],
    );
    currentNote = widget.portofolio['catatan']?.toString();
  }

  Future<void> _bukaHalamanPenilaian() async {
    final updatedMap = {
      ...widget.portofolio,
      'status': currentStatus,
      'rating': currentRating,
      'nilai': currentRating,
      'catatan': currentNote,
    };

    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => PenilaianPortofolioGuru(portofolio: updatedMap),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        currentRating = result['rating'] as int?;
        currentNote = result['catatan'] as String?;
      });
    }
  }

  void _konfirmasiAksi(bool setuju) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          setuju ? 'Setujui Portofolio?' : 'Tolak Portofolio?',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          setuju
              ? 'Portofolio ini akan diverifikasi dan berstatus Disetujui.'
              : 'Portofolio ini akan ditolak dan memerlukan revisi oleh siswa.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final newStatus = setuju ? 'Disetujui' : 'Ditolak';
              setState(() {
                currentStatus = newStatus;
              });
              final id = widget.portofolio['id']?.toString();
              if (id != null) {
                PortofolioDataStore().updateStatus(id, newStatus);
              }
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    setuju
                        ? 'Portofolio berhasil Disetujui!'
                        : 'Portofolio telah Ditolak.',
                  ),
                  backgroundColor: setuju ? successGreen : dangerRed,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: setuju ? successGreen : dangerRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              setuju ? 'Setujui' : 'Tolak',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String judul = widget.portofolio['judul'] ?? 'Karya Siswa';
    final String kategori = widget.portofolio['kategori'] ?? 'Portofolio';
    final String deskripsi = widget.portofolio['deskripsi'] ?? '-';
    final String peran = (widget.portofolio['peran'] ?? '').toString().trim();
    final List<String> skills = (widget.portofolio['skills'] as List<dynamic>?)
            ?.map((e) => e.toString().trim())
            .where((s) => s.isNotEmpty)
            .toList() ??
        (widget.portofolio['skills'] is String
            ? (widget.portofolio['skills'] as String)
                .split(',')
                .map((s) => s.trim())
                .where((s) => s.isNotEmpty)
                .toList()
            : []);
    final String link = (widget.portofolio['link'] ?? '').toString().trim();
    final String namaSiswa =
        widget.portofolio['nama_siswa'] ?? 'Siswa Edufolio';
    final String kelasSiswa = widget.portofolio['kelas'] ?? 'XII RPL B';
    final String tglUnggah = (widget.portofolio['tanggalUnggah'] ??
            widget.portofolio['waktu'] ??
            widget.portofolio['tanggal'] ??
            '')
        .toString();
    final String tglVerifikasi =
        (widget.portofolio['tanggalVerifikasi'] ??
                widget.portofolio['tanggal_verifikasi'] ??
                '')
            .toString();
    final String? fotoKarya = (widget.portofolio['imageUrl'] ??
            widget.portofolio['thumbnail'] ??
            widget.portofolio['file_pendukung'])
        ?.toString();
    final String previewImageUrl =
        (fotoKarya != null && fotoKarya.startsWith('http'))
            ? fotoKarya
            : (link.startsWith('http://') || link.startsWith('https://'))
                ? link
                : 'https://images.unsplash.com/photo-1589829545856-d10d557cf95f?auto=format&fit=crop&w=800&q=80';
    final String? siswaAvatarUrl = widget.portofolio['avatar']?.toString();
    final bool isGuru =
        AuthService.currentRole == null || AuthService.currentRole == 'Guru';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Detail Portofolio',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // INFORMASI SISWA PEMILIK PORTOFOLIO
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: const Color(0xFFCBD5E1),
                        backgroundImage: (siswaAvatarUrl != null &&
                                siswaAvatarUrl.startsWith('http'))
                            ? NetworkImage(siswaAvatarUrl)
                            : null,
                        child: (siswaAvatarUrl == null ||
                                !siswaAvatarUrl.startsWith('http'))
                            ? Text(
                                namaSiswa.isNotEmpty ? namaSiswa[0] : 'S',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E293B),
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              namaSiswa,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            Text(
                              kelasSiswa,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: currentStatus == 'Disetujui'
                              ? const Color(0xFFDCFCE7)
                              : currentStatus == 'Ditolak'
                                  ? const Color(0xFFFEE2E2)
                                  : const Color(0xFFFFEDD5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          currentStatus!,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: currentStatus == 'Disetujui'
                                ? const Color(0xFF16A34A)
                                : currentStatus == 'Ditolak'
                                    ? const Color(0xFFDC2626)
                                    : const Color(0xFFEA580C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // GAMBAR / PREVIEW SERTIFIKAT ASLI DARI SUPABASE
                Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                    image: DecorationImage(
                      image: NetworkImage(previewImageUrl),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // JUDUL PORTOFOLIO
                Text(
                  judul,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),

                const SizedBox(height: 4),

                // KATEGORI & WAKTU UNGGAH
                Text(
                  tglUnggah.isNotEmpty ? '$kategori • $tglUnggah' : kategori,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                  ),
                ),

                // WAKTU VERIFIKASI (JIKA SUDAH DIVERIFIKASI / DIUBAH GURU)
                if (tglVerifikasi.isNotEmpty && currentStatus != 'Menunggu') ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        currentStatus == 'Disetujui'
                            ? Icons.check_circle_outline_rounded
                            : Icons.highlight_off_rounded,
                        size: 14,
                        color: currentStatus == 'Disetujui'
                            ? const Color(0xFF16A34A)
                            : const Color(0xFFDC2626),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Diverifikasi: $tglVerifikasi',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: currentStatus == 'Disetujui'
                              ? const Color(0xFF16A34A)
                              : const Color(0xFFDC2626),
                        ),
                      ),
                    ],
                  ),
                ],

                // RINGKASAN HASIL PENILAIAN (SKALA 0 - 5)
                if (currentRating != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFDBEAFE)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ...List.generate(5, (idx) {
                              final filled = (idx + 1) <= currentRating!;
                              return Icon(
                                Icons.star_rounded,
                                size: 20,
                                color: filled
                                    ? const Color(0xFF4A85E8)
                                    : const Color(0xFFCBD5E1),
                              );
                            }),
                            const SizedBox(width: 8),
                            Text(
                              '$currentRating / 5',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F295C),
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDCE8FA),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                PortofolioItem.getRatingLabel(currentRating!),
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E3A8A),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (currentNote != null &&
                            currentNote!.trim().isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Catatan Guru: $currentNote',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF334155),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                // DESKRIPSI
                _buildSectionHeader('Deskripsi'),
                Text(
                  deskripsi.isNotEmpty ? deskripsi : '-',
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: Color(0xFF334155),
                  ),
                ),

                const SizedBox(height: 16),

                // PERAN (SELALU TAMPIL)
                _buildSectionHeader('Peran'),
                Text(
                  peran.isNotEmpty ? peran : 'Belum dicantumkan',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: peran.isNotEmpty
                        ? const Color(0xFF334155)
                        : const Color(0xFF94A3B8),
                  ),
                ),

                const SizedBox(height: 16),

                // SKILL (SELALU TAMPIL)
                _buildSectionHeader('Skill yang Terlibat'),
                if (skills.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: skills.map((skill) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          skill,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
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
                _buildSectionHeader('Link Pendukung'),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.link_rounded,
                        size: 18,
                        color: Color(0xFF254BD1),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          link.isNotEmpty ? link : '-',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF254BD1),
                            decoration: TextDecoration.underline,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: !isGuru
          ? null
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x0F000000),
                    blurRadius: 10,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // TOMBOL BERI / UBAH PENILAIAN (KHUSUS ROLE GURU)
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: _bukaHalamanPenilaian,
                      icon: const Icon(
                        Icons.star_outline_rounded,
                        size: 22,
                        color: Color(0xFF1D56B6),
                      ),
                      label: Text(
                        currentRating != null
                            ? 'Ubah Penilaian'
                            : 'Beri Penilaian',
                        style: const TextStyle(
                          color: Color(0xFF1D56B6),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: Color(0xFF1D56B6),
                          width: 1.8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        backgroundColor: Colors.white,
                      ),
                    ),
                  ),

                  if (currentStatus == 'Menunggu') ...[
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: () => _konfirmasiAksi(true),
                              icon: const Icon(
                                Icons.assignment_turned_in_outlined,
                                size: 20,
                                color: Colors.white,
                              ),
                              label: const Text(
                                'Setujui',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF22C55E),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: () => _konfirmasiAksi(false),
                              icon: const Icon(
                                Icons.disabled_by_default_outlined,
                                size: 20,
                                color: Colors.white,
                              ),
                              label: const Text(
                                'Tolak',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFEF4444),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1E293B),
        ),
      ),
    );
  }
}
