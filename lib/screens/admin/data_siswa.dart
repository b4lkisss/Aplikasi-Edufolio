
import 'package:flutter/material.dart';
import 'detail_siswa.dart';
import '../../constants/app_constants.dart';
import '../../services/master_data_service.dart';

class DataSiswa extends StatefulWidget {
  const DataSiswa({super.key});

  @override
  State<DataSiswa> createState() => _DataSiswaState();
}

class _DataSiswaState extends State<DataSiswa> {
  final Color primaryColor = const Color(0xFF356DA8);
  final Color fieldColor = const Color(0xFFD9D9D9);

  final TextEditingController searchController =
      TextEditingController();

  String selectedKelas = 'Kelas';
  String selectedJurusan = 'Jurusan';
  String selectedAngkatan = 'Angkatan';

  int currentPage = 1;
  final int itemsPerPage = 9;

  List<Map<String, dynamic>> daftarSiswa = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    if (MasterDataService.cachedSiswa.isNotEmpty) {
      daftarSiswa = List.from(MasterDataService.cachedSiswa);
      isLoading = false;
    }
    _fetchSiswaFromSupabase();
  }

  Future<void> _fetchSiswaFromSupabase() async {
    if (daftarSiswa.isEmpty) {
      setState(() => isLoading = true);
    }
    final data = await MasterDataService.getDaftarSiswa();
    if (mounted) {
      setState(() {
        isLoading = false;
        daftarSiswa = data;
      });
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // FILTER DATA SISWA (DIURUTKAN SESUAI ABJAD A-Z)
  List<Map<String, dynamic>> get filteredSiswa {
    final result = daftarSiswa.where((siswa) {
      final search = searchController.text.toLowerCase();

      final cocokPencarian =
          siswa['nama'].toString().toLowerCase().contains(search) ||
          siswa['nisn'].toString().contains(search);

      final cocokKelas = selectedKelas == 'Kelas' ||
          selectedKelas == 'Semua Kelas' ||
          siswa['kelas'] == selectedKelas;

      final cocokJurusan = selectedJurusan == 'Jurusan' ||
          selectedJurusan == 'Semua Jurusan' ||
          siswa['jurusan'] == selectedJurusan;

      final cocokAngkatan = selectedAngkatan == 'Angkatan' ||
          selectedAngkatan == 'Semua Angkatan' ||
          siswa['angkatan'] == selectedAngkatan;

      return cocokPencarian &&
          cocokKelas &&
          cocokJurusan &&
          cocokAngkatan;
    }).toList();

    result.sort(
      (a, b) => (a['nama'] ?? '')
          .toString()
          .trim()
          .toLowerCase()
          .compareTo((b['nama'] ?? '').toString().trim().toLowerCase()),
    );
    return result;
  }

  // TAMBAH SISWA
  void tambahSiswa() {
    tampilkanFormSiswa();
  }

  // EDIT SISWA
  void editSiswa(int index) {
    final siswa = daftarSiswa[index];
    tampilkanFormSiswa(siswa: siswa, index: index);
  }

  // FORM TAMBAH DAN EDIT
  void tampilkanFormSiswa({
    Map<String, dynamic>? siswa,
    int? index,
  }) {
    final namaController =
        TextEditingController(text: siswa?['nama'] ?? '');

    final nisnController =
        TextEditingController(text: siswa?['nisn'] ?? '');

    final emailController =
        TextEditingController(text: siswa?['email'] ?? '');

    final usernameController =
        TextEditingController(text: siswa?['username'] ?? '');

    final passwordController = TextEditingController();
    final konfirmasiPasswordController = TextEditingController();

    bool showPassword = false;
    bool showKonfirmasi = false;

    final List<String> opsiKelas = List.from(AppConstants.daftarKelas);
    final List<String> opsiJurusan = List.from(AppConstants.daftarJurusan);
    final List<String> opsiAngkatan = ['2024', '2025', '2026'];

    final String? rawKelas = siswa?['kelas']?.toString().trim();
    final String? rawJurusan = siswa?['jurusan']?.toString().trim();
    final String? rawAngkatan = siswa?['angkatan']?.toString().trim();

    if (rawKelas != null && rawKelas.isNotEmpty && !opsiKelas.contains(rawKelas)) {
      opsiKelas.insert(0, rawKelas);
    }
    if (rawJurusan != null && rawJurusan.isNotEmpty && !opsiJurusan.contains(rawJurusan)) {
      opsiJurusan.insert(0, rawJurusan);
    }
    if (rawAngkatan != null && rawAngkatan.isNotEmpty && !opsiAngkatan.contains(rawAngkatan)) {
      opsiAngkatan.insert(0, rawAngkatan);
    }

    String? kelas = (rawKelas != null && rawKelas.isNotEmpty) ? rawKelas : null;
    String? jurusan = (rawJurusan != null && rawJurusan.isNotEmpty) ? rawJurusan : null;
    String? angkatan = (rawAngkatan != null && rawAngkatan.isNotEmpty) ? rawAngkatan : null;
    String? formError;
    bool isSubmitting = false;

    final parentContext = context;

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (innerContext, setSheetState) {
            final bottomInset = MediaQuery.of(sheetContext).viewInsets.bottom;
            final bottomSafe = MediaQuery.of(sheetContext).viewPadding.bottom;

            return Padding(
              padding: EdgeInsets.only(bottom: bottomInset),
              child: Container(
                width: double.infinity,
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(sheetContext).size.height * 0.9,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomSafe),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // GARIS ATAS
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),

                      // JUDUL: Edit Data Siswa / Tambah Data Siswa
                      Text(
                        siswa == null ? 'Tambah Data Siswa' : 'Edit Data Siswa',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // NAMA
                      _buildSheetInput(
                        'Nama',
                        namaController,
                        'Contoh: Balqis Demes',
                      ),

                      // NISN
                      _buildSheetInput(
                        'NISN',
                        nisnController,
                        'Contoh: 1234567890',
                        keyboardType: TextInputType.number,
                      ),

                      // KELAS
                      _buildSheetDropdown(
                        'Kelas',
                        kelas,
                        opsiKelas,
                        (val) {
                          if (val != null) {
                            setSheetState(() => kelas = val);
                          }
                        },
                        hint: 'Pilih Kelas',
                      ),

                      // JURUSAN
                      _buildSheetDropdown(
                        'Jurusan',
                        jurusan,
                        opsiJurusan,
                        (val) {
                          if (val != null) {
                            setSheetState(() => jurusan = val);
                          }
                        },
                        hint: 'Pilih Jurusan',
                      ),

                      // ANGKATAN
                      _buildSheetDropdown(
                        'Angkatan',
                        angkatan,
                        opsiAngkatan,
                        (val) {
                          if (val != null) {
                            setSheetState(() => angkatan = val);
                          }
                        },
                        hint: 'Pilih Angkatan',
                      ),

                      const SizedBox(height: 4),

                      // SECTION DATA AKUN (EMAIL, USERNAME, PASSWORD)
                      Text(
                        'Data Akun',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // EMAIL
                      _buildSheetInput(
                        'Email',
                        emailController,
                        'Contoh: siswa@edufolio.com',
                        keyboardType: TextInputType.emailAddress,
                      ),

                      // USERNAME
                      _buildSheetInput(
                        'Username',
                        usernameController,
                        'Contoh: balqis123',
                      ),

                      // PASSWORD
                      _buildSheetPasswordInput(
                        'Password',
                        passwordController,
                        siswa == null ? 'Buat Password Akun' : 'Kosongkan jika tidak ingin diubah',
                        showPassword,
                        () {
                          setSheetState(() {
                            showPassword = !showPassword;
                          });
                        },
                      ),

                      // KONFIRMASI PASSWORD
                      _buildSheetPasswordInput(
                        'Konfirmasi Password',
                        konfirmasiPasswordController,
                        'Ulangi Password Akun',
                        showKonfirmasi,
                        () {
                          setSheetState(() {
                            showKonfirmasi = !showKonfirmasi;
                          });
                        },
                      ),

                      const SizedBox(height: 10),

                      if (formError != null) ...[
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFFECACA)),
                          ),
                          child: Text(
                            formError!,
                            style: const TextStyle(
                              color: Color(0xFFDC2626),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],

                      // TOMBOL SIMPAN DATA
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          onPressed: isSubmitting
                              ? null
                              : () async {
                                  FocusScope.of(innerContext).unfocus();

                                  if (namaController.text.trim().isEmpty ||
                                      nisnController.text.trim().isEmpty) {
                                    setSheetState(() {
                                      formError = 'Nama dan NISN wajib diisi!';
                                    });
                                    return;
                                  }

                                  if (!RegExp(r'^\d{10}$')
                                      .hasMatch(nisnController.text.trim())) {
                                    setSheetState(() {
                                      formError =
                                          'NISN harus terdiri dari 10 angka!';
                                    });
                                    return;
                                  }

                                  if (kelas == null ||
                                      jurusan == null ||
                                      angkatan == null) {
                                    setSheetState(() {
                                      formError =
                                          'Silakan pilih Kelas, Jurusan, dan Angkatan terlebih dahulu!';
                                    });
                                    return;
                                  }

                                  final emailVal = emailController.text.trim();
                                  if (emailVal.isNotEmpty &&
                                      !emailVal.contains('@')) {
                                    setSheetState(() {
                                      formError = 'Format email tidak valid!';
                                    });
                                    return;
                                  }

                                  final pass = passwordController.text.trim();
                                  final konfirmPass =
                                      konfirmasiPasswordController.text.trim();

                                  if (siswa == null && pass.isEmpty) {
                                    setSheetState(() {
                                      formError =
                                          'Password akun wajib diisi untuk siswa baru!';
                                    });
                                    return;
                                  }

                                  if (pass.isNotEmpty && pass != konfirmPass) {
                                    setSheetState(() {
                                      formError =
                                          'Konfirmasi password tidak cocok!';
                                    });
                                    return;
                                  }

                                  final nisn = nisnController.text.trim();
                                  final nisnSudahAda = daftarSiswa.any((item) {
                                    return item['nisn']?.toString().trim() ==
                                            nisn &&
                                        (index == null ||
                                            daftarSiswa.indexOf(item) != index);
                                  });

                                  if (nisnSudahAda) {
                                    setSheetState(() {
                                      formError =
                                          'NISN "$nisn" sudah terdaftar pada akun siswa lain!';
                                    });
                                    return;
                                  }

                                  final namaFinal = namaController.text.trim();
                                  final nisnFinal = nisn;
                                  final kelasFinal = kelas!;
                                  final jurusanFinal = jurusan!;
                                  final angkatanFinal = angkatan!;
                                  final emailFinal = emailVal;
                                  final usernameFinal =
                                      usernameController.text.trim();
                                  final siswaIdFinal = index != null
                                      ? daftarSiswa[index]['id']
                                      : null;

                                  setSheetState(() {
                                    isSubmitting = true;
                                    formError = null;
                                  });

                                  // Sync ke Supabase
                                  if (index == null) {
                                    final res =
                                        await MasterDataService.tambahSiswa(
                                      nama: namaFinal,
                                      nisn: nisnFinal,
                                      email: emailFinal,
                                      password: pass,
                                      kelas: kelasFinal,
                                      jurusan: jurusanFinal,
                                      angkatan: angkatanFinal,
                                      username: usernameFinal,
                                    );

                                    if (res['success'] == true) {
                                      if (sheetContext.mounted) {
                                        Navigator.pop(sheetContext);
                                      }
                                      await _fetchSiswaFromSupabase();
                                      if (mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Siswa berhasil ditambahkan ke Supabase',
                                            ),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                      }
                                    } else {
                                      setSheetState(() {
                                        isSubmitting = false;
                                        formError = res['message']?.toString() ??
                                            'Gagal menambahkan siswa ke database';
                                      });
                                    }
                                  } else {
                                    bool success = true;
                                    if (siswaIdFinal != null) {
                                      success =
                                          await MasterDataService.updateSiswa(
                                        id: siswaIdFinal,
                                        nama: namaFinal,
                                        nisn: nisnFinal,
                                        email: emailFinal,
                                        kelas: kelasFinal,
                                        jurusan: jurusanFinal,
                                        angkatan: angkatanFinal,
                                        password: pass.isNotEmpty ? pass : null,
                                      );
                                    }

                                    if (!success) {
                                      setSheetState(() {
                                        isSubmitting = false;
                                        formError =
                                            'Gagal memperbarui data siswa ke database.';
                                      });
                                      return;
                                    }

                                    if (sheetContext.mounted) {
                                      Navigator.pop(sheetContext);
                                    }
                                    await _fetchSiswaFromSupabase();
                                    if (mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Data siswa berhasil diperbarui',
                                          ),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    }
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.2,
                                  ),
                                )
                              : const Text(
                                  'Simpan Data',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // HAPUS SISWA (SESUAI GAMBAR CONTOH)
  void hapusSiswa(int index) {
    final siswa = daftarSiswa[index];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(horizontal: 36),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ICON TONG SAMPAH BULAT MERAH
                Container(
                  width: 86,
                  height: 86,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEF5350),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.delete_rounded,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // JUDUL: Hapus Data Siswa?
                const Text(
                  'Hapus Data Siswa?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 8),

                // DESKRIPSI
                Text(
                  'Apakah Anda yakin ingin menghapus data\n${siswa['nama']} ?',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Colors.black87,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 22),

                // DUA TOMBOL: BATAL & HAPUS
                Row(
                  children: [
                    // TOMBOL BATAL (OUTLINE BIRU)
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: primaryColor, width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            'Batal',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: primaryColor,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // TOMBOL HAPUS (MERAH)
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () async {
                            final siswaId = daftarSiswa[index]['id'];
                            setState(() {
                              daftarSiswa.removeAt(index);

                              if (currentPage > 1 &&
                                  (currentPage - 1) * itemsPerPage >=
                                      filteredSiswa.length) {
                                currentPage--;
                              }
                            });

                            Navigator.pop(dialogContext);

                            if (siswaId != null) {
                              await MasterDataService.hapusSiswa(siswaId);
                            }

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Data siswa berhasil dihapus'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE53935),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Hapus',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // DETAIL SISWA (MEMBUKA HALAMAN DETAIL SISWA SESUAI GAMBAR CONTOH)
  void tampilkanDetailSiswa(Map<String, dynamic> siswa) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailSiswa(siswa: siswa),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = filteredSiswa;

    final totalPages =
        (data.length / itemsPerPage).ceil();

    final safePage = totalPages == 0
        ? 1
        : currentPage.clamp(1, totalPages);

    final startIndex = (safePage - 1) * itemsPerPage;

    final endIndex =
        (startIndex + itemsPerPage).clamp(0, data.length);

    final pageData = data.sublist(startIndex, endIndex);

    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Column(
          children: [

            // HEADER
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 10,
              ),

              child: Row(
                children: [

                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                    },

                    child: const Row(
                      children: [
                        Icon(Icons.arrow_back, size: 20),
                        SizedBox(width: 5),
                        Text(
                          'Data Siswa',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  IconButton(
                    onPressed: () {},
                    icon: Icon(
                      Icons.notifications,
                      color: primaryColor,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),

            // PENCARIAN (FULL WIDTH)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
              ),
              child: SizedBox(
                height: 36,
                child: TextField(
                  controller: searchController,
                  onChanged: (value) {
                    setState(() {
                      currentPage = 1;
                    });
                  },
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 11,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Cari nama/NISN...',
                    hintStyle: TextStyle(
                      color: const Color(0xB3356DA8),
                      fontSize: 11,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFF64AFCF),
                      size: 18,
                    ),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 30,
                    ),
                    filled: true,
                    fillColor: fieldColor,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // BARIS FILTER DAN TOMBOL TAMBAH SISWA (SEJAJAR & UKURAN SAMA PERSIS)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  Expanded(
                    child: _filterDropdown(
                      selectedKelas,
                      [
                        'Kelas',
                        ...AppConstants.daftarKelas,
                      ],
                      (value) {
                        setState(() {
                          selectedKelas = value!;
                          currentPage = 1;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _filterDropdown(
                      selectedJurusan,
                      [
                        'Jurusan',
                        ...AppConstants.daftarJurusan,
                      ],
                      (value) {
                        setState(() {
                          selectedJurusan = value!;
                          currentPage = 1;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _filterDropdown(
                      selectedAngkatan,
                      [
                        'Angkatan',
                        '2024',
                        '2025',
                        '2026',
                      ],
                      (value) {
                        setState(() {
                          selectedAngkatan = value!;
                          currentPage = 1;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),

                  // TOMBOL TAMBAH SISWA (UKURAN PERSIS SAMA DENGAN DATA GURU)
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: tambahSiswa,
                    child: Container(
                      height: 38,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add,
                            size: 18,
                            color: Colors.white,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Tambah Siswa',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // DAFTAR SISWA
            Expanded(
              child: RefreshIndicator(
                color: primaryColor,
                onRefresh: _fetchSiswaFromSupabase,
                child: (isLoading && daftarSiswa.isEmpty)
                    ? const Center(child: CircularProgressIndicator())
                    : pageData.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              SizedBox(height: 180),
                              Center(
                                child: Text(
                                  'Data siswa tidak ditemukan',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          )
                        : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        itemCount: pageData.length,
                        separatorBuilder: (context, index) {
                          return const SizedBox(height: 10);
                        },
                        itemBuilder: (context, index) {
                          final siswa = pageData[index];

                          final originalIndex =
                              daftarSiswa.indexOf(siswa);

                          return _buildStudentItem(
                            siswa,
                            originalIndex,
                          );
                        },
                      ),
              ),
            ),

            const SizedBox(height: 12),

            // PAGINATION
            Padding(
              padding: const EdgeInsets.only(
                bottom: 8,
                left: 10,
                right: 10,
              ),

              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  IconButton(
                    onPressed: safePage > 1
                        ? () {
                            setState(() {
                              currentPage--;
                            });
                          }
                        : null,

                    icon: Icon(
                      Icons.chevron_left,
                      color: primaryColor,
                    ),

                    iconSize: 19,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 28,
                    ),
                  ),

                  if (totalPages > 0)
                    ...List.generate(totalPages, (index) {
                      final page = index + 1;
                      final selected = safePage == page;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            currentPage = page;
                          });
                        },

                        child: Container(
                          width: 25,
                          height: 25,
                          margin: const EdgeInsets.symmetric(
                            horizontal: 5,
                          ),

                          alignment: Alignment.center,

                          decoration: BoxDecoration(
                            color: selected
                                ? primaryColor
                                : fieldColor,
                            borderRadius: BorderRadius.circular(5),
                          ),

                          child: Text(
                            '$page',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: selected
                                  ? Colors.white
                                  : Colors.black,
                            ),
                          ),
                        ),
                      );
                    }),

                  IconButton(
                    onPressed: safePage < totalPages
                        ? () {
                            setState(() {
                              currentPage++;
                            });
                          }
                        : null,

                    icon: Icon(
                      Icons.chevron_right,
                      color: primaryColor,
                    ),

                    iconSize: 19,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 28,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  // ITEM SISWA
  Widget _buildStudentItem(
    Map<String, dynamic> siswa,
    int originalIndex,
  ) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),

      child: InkWell(
        borderRadius: BorderRadius.circular(10),

        // KLIK CARD UNTUK MELIHAT DETAIL
        onTap: () {
          tampilkanDetailSiswa(siswa);
        },

        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 9,
            vertical: 10,
          ),

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: const Color(0xFFE5E5E5),
              width: 1,
            ),
          ),

          child: Row(
            children: [

              // FOTO SISWA
              CircleAvatar(
                radius: 25,
                backgroundColor: fieldColor,
                backgroundImage: (siswa['avatarUrl'] != null &&
                        siswa['avatarUrl'].toString().startsWith('http'))
                    ? NetworkImage(siswa['avatarUrl'].toString())
                    : null,
                child: (siswa['avatarUrl'] == null ||
                        !siswa['avatarUrl'].toString().startsWith('http'))
                    ? Icon(
                        siswa['avatar'] == 0 ? Icons.person : Icons.face,
                        color: primaryColor,
                        size: 30,
                      )
                    : null,
              ),

              const SizedBox(width: 10),

              // NAMA DAN KELAS
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [

                    Text(
                      siswa['nama'],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      siswa['kelas'],
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.black54,
                      ),
                    ),

                  ],
                ),
              ),

              // TOMBOL EDIT
              IconButton(
                onPressed: () {
                  editSiswa(originalIndex);
                },
                icon: const Icon(
                  Icons.edit,
                  size: 19,
                  color: Colors.black,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: fieldColor,
                  padding: const EdgeInsets.all(5),
                  minimumSize: const Size(29, 29),
                ),
              ),

              const SizedBox(width: 5),

              // TOMBOL HAPUS
              IconButton(
                onPressed: () {
                  hapusSiswa(originalIndex);
                },
                icon: const Icon(
                  Icons.delete,
                  size: 19,
                  color: Colors.black,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: fieldColor,
                  padding: const EdgeInsets.all(5),
                  minimumSize: const Size(29, 29),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }


  // INPUT FORM BOTTOM SHEET (BORDER STYLE)
  Widget _buildSheetInput(
    String label,
    TextEditingController controller,
    String hint, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 44,
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              style: TextStyle(
                fontSize: 12,
                color: primaryColor,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade400,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: primaryColor,
                    width: 1,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: primaryColor,
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: primaryColor,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // INPUT PASSWORD BOTTOM SHEET
  Widget _buildSheetPasswordInput(
    String label,
    TextEditingController controller,
    String hint,
    bool isVisible,
    VoidCallback toggleVisibility,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 44,
            child: TextField(
              controller: controller,
              obscureText: !isVisible,
              style: TextStyle(
                fontSize: 12,
                color: primaryColor,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade400,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                suffixIcon: IconButton(
                  onPressed: toggleVisibility,
                  icon: Icon(
                    isVisible ? Icons.visibility : Icons.visibility_off,
                    size: 18,
                    color: primaryColor,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: primaryColor,
                    width: 1,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: primaryColor,
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: primaryColor,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // DROPDOWN FORM BOTTOM SHEET (BORDER STYLE)
  Widget _buildSheetDropdown(
    String label,
    String? value,
    List<String> items,
    ValueChanged<String?> onChanged, {
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: primaryColor,
                width: 1,
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                menuMaxHeight: 300,
                hint: Text(
                  hint ?? 'Pilih $label',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                isExpanded: true,
                icon: Icon(
                  Icons.keyboard_arrow_down,
                  color: primaryColor,
                  size: 20,
                ),
                style: TextStyle(
                  fontSize: 12,
                  color: primaryColor,
                ),
                dropdownColor: Colors.white,
                items: items.map((item) {
                  return DropdownMenuItem(
                    value: item,
                    child: Text(
                      item,
                      style: TextStyle(
                        fontSize: 12,
                        color: primaryColor,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // DROPDOWN FILTER
  Widget _filterDropdown(
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFFCBD5E1),
          width: 1.2,
        ),
      ),
      alignment: Alignment.center,
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          menuMaxHeight: 300,
          isDense: true,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            size: 17,
            color: Colors.black87,
          ),
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.w600,
          ),
          dropdownColor: Colors.white,
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(
                item,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: const Color(0xFF1E293B),
                  fontWeight: item == value
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  // INPUT FORM DIALOG
  Widget _formInput(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            label,
            style: TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 5),

          TextField(
            controller: controller,
            keyboardType: keyboardType,

            decoration: InputDecoration(
              filled: true,
              fillColor: fieldColor,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10,
              ),

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // DROPDOWN FORM
  Widget _formDropdown(
    String label,
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            label,
            style: TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 5),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),

            decoration: BoxDecoration(
              color: fieldColor,
              borderRadius: BorderRadius.circular(7),
            ),

            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                menuMaxHeight: 300,
                isExpanded: true,

                items: items.map((item) {
                  return DropdownMenuItem(
                    value: item,
                    child: Text(
                      item,
                      style: const TextStyle(fontSize: 12),
                    ),
                  );
                }).toList(),

                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
