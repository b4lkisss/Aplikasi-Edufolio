import 'package:flutter/material.dart';
import '../siswa/portofolio_data.dart';

class PenilaianPortofolioGuru extends StatefulWidget {
  final Map<String, dynamic> portofolio;

  const PenilaianPortofolioGuru({
    super.key,
    required this.portofolio,
  });

  @override
  State<PenilaianPortofolioGuru> createState() =>
      _PenilaianPortofolioGuruState();
}

class _PenilaianPortofolioGuruState extends State<PenilaianPortofolioGuru> {
  static const Color navyDark = Color(0xFF0F295C);
  static const Color primaryBlue = Color(0xFF1D56B6);
  static const Color starActiveBlue = Color(0xFF4A85E8);
  static const Color softBlueBg = Color(0xFFDCE8FA);
  static const Color pageBg = Color(0xFFF4F7FB);

  late int selectedRating;
  late TextEditingController catatanController;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    final initial = PortofolioItem.normalizeRating(
      widget.portofolio['rating'] ?? widget.portofolio['nilai'],
    );
    selectedRating = initial ?? 0;
    catatanController = TextEditingController(
      text: widget.portofolio['catatan']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    catatanController.dispose();
    super.dispose();
  }

  Future<void> _simpanPenilaian() async {
    final id = widget.portofolio['id']?.toString();
    final note = catatanController.text.trim();

    setState(() {
      isSaving = true;
    });

    bool saved = true;
    if (id != null && id.isNotEmpty) {
      saved = await PortofolioDataStore().updatePenilaian(
        id,
        rating: selectedRating,
        catatan: note,
      );
      await PortofolioDataStore().fetchFromSupabase();
    }

    if (!mounted) return;
    setState(() {
      isSaving = false;
    });

    final ket = PortofolioItem.getRatingLabel(selectedRating);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Penilaian berhasil disimpan ($selectedRating/5 • $ket)'
              : 'Penilaian disimpan secara lokal, periksa koneksi database.',
        ),
        backgroundColor:
            saved ? const Color(0xFF16A34A) : const Color(0xFFD97706),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );

    Navigator.pop(context, {
      'rating': selectedRating,
      'catatan': note,
    });
  }

  Widget _buildStarItem(int starIndex) {
    final bool isFilled = starIndex <= selectedRating;
    return InkWell(
      borderRadius: BorderRadius.circular(28),
      onTap: () {
        setState(() {
          // Klik ulang bintang yang sedang dipilih akan mengembalikan nilai ke 0
          if (selectedRating == starIndex) {
            selectedRating = 0;
          } else {
            selectedRating = starIndex;
          }
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
        child: isFilled
            ? const Icon(
                Icons.star_rounded,
                size: 46,
                color: starActiveBlue,
              )
            : Stack(
                alignment: Alignment.center,
                children: const [
                  Icon(
                    Icons.star_rounded,
                    size: 46,
                    color: Color(0xFFBFD3F2),
                  ),
                  Icon(
                    Icons.star_rounded,
                    size: 36,
                    color: Color(0xFFEAF1FD),
                  ),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String namaSiswa =
        (widget.portofolio['nama_siswa'] ?? 'Siswa Edufolio').toString();
    final String kelasSiswa =
        (widget.portofolio['kelas'] ?? 'XII RPL B').toString();
    final String nisnRaw = (widget.portofolio['nisn'] ?? '').toString().trim();
    final String nisnSiswa =
        (nisnRaw.isNotEmpty && nisnRaw != '-') ? nisnRaw : '-';
    final String? avatarUrl = widget.portofolio['avatar']?.toString();
    final String ratingLabel = PortofolioItem.getRatingLabel(selectedRating);

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        backgroundColor: pageBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: navyDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Penilaian Portofolio',
          style: TextStyle(
            color: navyDark,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // HEADER PROFIL SISWA (FLAT & BERSIH TANPA CARD BERTUMPUK)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: softBlueBg,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(color: Colors.white, width: 3),
                            image: DecorationImage(
                              image: PortofolioItem.getAvatarImageProvider(
                                null,
                                avatarUrl,
                              ),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                namaSiswa,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: navyDark,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$kelasSiswa  •  NISN $nisnSiswa',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFF475569),
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // AREA UTAMA PENILAIAN (SATU CONTAINER PUTIH BERSIH TANPA CARD DI DALAM CARD)
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Penilaian Portofolio',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: navyDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Berikan rating untuk hasil karya siswa (ketuk bintang aktif untuk reset ke 0)',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF64748B),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // 5 BINTANG SKALA 0 - 5
                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            children: List.generate(
                              5,
                              (index) => _buildStarItem(index + 1),
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        // ANGKA RATING X / 5
                        Center(
                          child: Text(
                            '$selectedRating / 5',
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              color: navyDark,
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        // PILL KETERANGAN OTOMATIS
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: softBlueBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              ratingLabel,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E3A8A),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 22),
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: Color(0xFFE2E8F0),
                        ),
                        const SizedBox(height: 18),

                        // LABEL CATATAN GURU
                        const Text(
                          'Catatan Guru',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                            color: navyDark,
                          ),
                        ),

                        const SizedBox(height: 10),

                        // TEXTFIELD CATATAN GURU
                        TextField(
                          controller: catatanController,
                          maxLines: 4,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: Color(0xFF1E293B),
                            height: 1.45,
                          ),
                          decoration: InputDecoration(
                            hintText:
                                'Tuliskan komentar, kelebihan, dan hal-hal yang perlu ditingkatkan dari portofolio siswa...',
                            hintStyle: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF94A3B8),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.all(14),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFCBD5E1),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFCBD5E1),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: primaryBlue,
                                width: 1.8,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 22),

                        // TOMBOL SIMPAN PENILAIAN
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: isSaving ? null : _simpanPenilaian,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryBlue,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: isSaving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.2,
                                    ),
                                  )
                                : const Text(
                                    'Simpan Penilaian',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
