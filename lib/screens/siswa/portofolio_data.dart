import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/portofolio_service.dart';
import '../../services/storage_service.dart';

class PortofolioItem {
  static const String defaultAvatar = 'assets/images/default_avatar.png';

  static ImageProvider getAvatarImageProvider(Uint8List? bytes, String? url) {
    if (bytes != null && bytes.isNotEmpty) {
      return MemoryImage(bytes);
    }
    if (url != null && url.trim().isNotEmpty && url.startsWith('http')) {
      return NetworkImage(url.trim());
    }
    return const AssetImage(defaultAvatar);
  }

  /// Keterangan otomatis untuk rating skala 0 - 5
  static String getRatingLabel(int rating) {
    switch (rating.clamp(0, 5)) {
      case 0:
        return 'Belum Memenuhi Kriteria';
      case 1:
        return 'Kurang';
      case 2:
        return 'Perlu Ditingkatkan';
      case 3:
        return 'Cukup Baik';
      case 4:
        return 'Sangat Baik';
      case 5:
        return 'Istimewa';
      default:
        return 'Belum Memenuhi Kriteria';
    }
  }

  /// Normalisasi nilai dari database (0-5 langsung dipakai; jika ada nilai lama > 5 dikonversi ke skala 0-5)
  static int? normalizeRating(dynamic rawNilai) {
    if (rawNilai == null) return null;
    final parsed = int.tryParse(rawNilai.toString());
    if (parsed == null) return null;
    if (parsed <= 5) return parsed.clamp(0, 5);
    return (parsed / 20).round().clamp(0, 5);
  }

  final String id;
  final String judul;
  final String kategori; // Prestasi & Lomba, Sertifikat, Projek, Organisasi
  final String tingkat; // Sekolah, Kecamatan / Kota, Provinsi, Nasional, Internasional
  final String tanggal;
  final String deskripsi;
  final String peran;
  final List<String> skills;
  final String link;
  String status; // Disetujui, Menunggu, Ditolak
  final String? imageUrl;
  final Uint8List? imageBytes;
  final String tanggalUnggah;
  final String namaSiswa;
  final String kelas;
  final String nisn;
  final String avatarUrl;
  String? catatan;
  int? rating; // Skala 0 - 5
  final String? tanggalVerifikasi;

  final String? idSiswa;

  PortofolioItem({
    required this.id,
    required this.judul,
    required this.kategori,
    this.tingkat = 'Provinsi',
    required this.tanggal,
    required this.deskripsi,
    this.peran = '',
    List<String>? skills,
    required this.link,
    this.status = 'Disetujui',
    this.imageUrl,
    this.imageBytes,
    this.tanggalUnggah = '12 Apr 2025',
    this.namaSiswa = 'Siswa',
    this.kelas = 'XII RPL B',
    this.nisn = '-',
    this.avatarUrl = defaultAvatar,
    this.catatan,
    this.rating,
    this.tanggalVerifikasi,
    this.idSiswa,
  }) : skills = skills ?? [];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'kategori': kategori,
      'tingkat': tingkat,
      'tanggal': tanggal,
      'deskripsi': deskripsi,
      'peran': peran,
      'skills': skills,
      'link': link,
      'status': status,
      'imageUrl': imageUrl,
      'thumbnail': imageUrl,
      'tanggalUnggah': tanggalUnggah,
      'waktu': tanggalUnggah,
      'nama_siswa': namaSiswa,
      'kelas': kelas,
      'nisn': nisn,
      'avatar': avatarUrl,
      'catatan': catatan,
      'id_siswa': idSiswa,
      'rating': rating,
      'nilai': rating,
      'tanggalVerifikasi': tanggalVerifikasi,
      'tanggal_verifikasi': tanggalVerifikasi,
    };
  }
}

class SiswaProfile {
  String nama;
  String nisn;
  String kelas;
  String jurusan;
  String email;
  String noTelpon;
  String jenisKelamin;
  String avatarUrl;
  Uint8List? avatarBytes;

  SiswaProfile({
    this.nama = 'Siswa',
    this.nisn = '-',
    this.kelas = '',
    this.jurusan = '',
    this.email = '',
    this.noTelpon = '-',
    this.jenisKelamin = '',
    this.avatarUrl = 'assets/images/default_avatar.png',
    this.avatarBytes,
  });
}

class GuruProfile {
  String nama;
  String nip;
  String bidang;
  String email;
  String tglLahir;
  String noTelpon;
  String jenisKelamin;
  String avatarUrl;
  Uint8List? avatarBytes;

  GuruProfile({
    this.nama = 'Guru',
    this.nip = '-',
    this.bidang = 'Guru Pengajar',
    this.email = '',
    this.tglLahir = '-',
    this.noTelpon = '-',
    this.jenisKelamin = '',
    this.avatarUrl = 'assets/images/default_avatar.png',
    this.avatarBytes,
  });
}

class AdminProfile {
  String nama;
  String email;
  String noTelpon;
  String jenisKelamin;
  String tglLahir;
  String avatarUrl;
  Uint8List? avatarBytes;

  AdminProfile({
    this.nama = 'Administrator',
    this.email = 'admin@edufolio.com',
    this.noTelpon = '-',
    this.jenisKelamin = '',
    this.tglLahir = '-',
    this.avatarUrl = 'assets/images/default_avatar.png',
    this.avatarBytes,
  });
}

class AppNotification {
  final String id;
  final String title;
  final String message;
  final String time;
  bool isRead;
  final String role; // 'siswa', 'guru', 'admin'
  final IconData icon;
  final Color iconColor;
  final String? portofolioIdStr;
  final int? portofolioId;
  final String? targetSiswaNisn;
  final String? targetSiswaId;
  final String? targetSiswaNama;

  String get roleTarget => role;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    this.isRead = false,
    this.role = 'guru',
    this.icon = Icons.notifications_rounded,
    this.iconColor = const Color(0xFF254BD1),
    this.portofolioIdStr,
    this.portofolioId,
    this.targetSiswaNisn,
    this.targetSiswaId,
    this.targetSiswaNama,
  });
}

class PortofolioDataStore {
  static const String defaultAvatar = PortofolioItem.defaultAvatar;
  static final PortofolioDataStore _instance = PortofolioDataStore._internal();
  factory PortofolioDataStore() => _instance;
  PortofolioDataStore._internal();

  final ValueNotifier<List<PortofolioItem>> portofolioList =
      ValueNotifier<List<PortofolioItem>>([]);

  final ValueNotifier<bool> isLoadingPortofolio = ValueNotifier<bool>(false);
  bool hasLoadedPortofolioOnce = false;
  Future<void>? _inFlightPortofolioFetch;

  final ValueNotifier<SiswaProfile> profile =
      ValueNotifier<SiswaProfile>(SiswaProfile());

  final ValueNotifier<GuruProfile> guruProfile =
      ValueNotifier<GuruProfile>(GuruProfile());

  final ValueNotifier<AdminProfile> adminProfile =
      ValueNotifier<AdminProfile>(AdminProfile());

  // NOTIFIKASI TERSINKRONISASI (BERSIH DARI DATA DUMMY)
  final ValueNotifier<List<AppNotification>> notifications =
      ValueNotifier<List<AppNotification>>([]);

  // Baseline ID portofolio per NIP Guru baru (static agar aman saat Flutter Hot Reload pada singleton)
  static final Map<String, int> _guruBaselineByNip = {};

  // Status baca & hapus notifikasi per akun user agar tidak ter-reset saat fetchFromSupabase & aman saat Hot Reload
  static final Set<String> _readNotificationKeys = {};
  static final Set<String> _deletedNotificationKeys = {};

  void setGuruBaseline(String nip, int maxPortofolioId) {
    final clean = nip.trim();
    if (clean.isEmpty) return;
    _guruBaselineByNip[clean] = maxPortofolioId;
    refreshNotifications();
  }

  bool hasGuruBaseline(String nip) {
    return _guruBaselineByNip.containsKey(nip.trim());
  }

  int getGuruBaseline(String? nip) {
    if (nip == null || nip.trim().isEmpty) return 0;
    return _guruBaselineByNip[nip.trim()] ?? 0;
  }

  int get currentMaxPortofolioId {
    int maxId = 0;
    for (final item in portofolioList.value) {
      final parsed = int.tryParse(item.id) ?? 0;
      // Abaikan timestamp sementara (13 digit) saat menghitung ID database tertinggi
      if (parsed > 0 && parsed < 1000000000 && parsed > maxId) {
        maxId = parsed;
      }
    }
    return maxId;
  }

  String _getActiveUserKey(String role) {
    final r = role.toLowerCase();
    if (r == 'siswa') {
      final user =
          AuthService.currentRole == 'Siswa' ? AuthService.currentUser : null;
      final nisn = user?['nisn']?.toString() ?? profile.value.nisn;
      final idSiswa = user?['id_siswa']?.toString() ?? '';
      return 'siswa_${nisn.trim()}_$idSiswa';
    } else if (r == 'guru') {
      final user =
          AuthService.currentRole == 'Guru' ? AuthService.currentUser : null;
      final nip = user?['nip']?.toString() ?? guruProfile.value.nip;
      return 'guru_${nip.trim()}';
    }
    return 'admin';
  }

  bool _isNotificationForActiveSiswa(AppNotification n) {
    if (n.role != 'siswa') return false;

    final user = AuthService.currentRole == 'Siswa' ? AuthService.currentUser : null;
    final activeNisn = (user?['nisn']?.toString() ?? profile.value.nisn).trim();
    final activeIdSiswa = (user?['id_siswa']?.toString() ?? '').trim();
    final activeNama =
        (user?['nama_siswa']?.toString() ?? profile.value.nama).trim().toLowerCase();

    final notifNisn = (n.targetSiswaNisn ?? '').trim();
    final notifIdSiswa = (n.targetSiswaId ?? '').trim();
    final notifNama = (n.targetSiswaNama ?? '').trim().toLowerCase();

    // 1. Jika NISN siswa aktif & NISN pemilik portofolio sama-sama ada, wajib cocok
    if (activeNisn.isNotEmpty &&
        activeNisn != '-' &&
        notifNisn.isNotEmpty &&
        notifNisn != '-') {
      return activeNisn == notifNisn;
    }

    // 2. Jika id_siswa sama-sama ada, wajib cocok
    if (activeIdSiswa.isNotEmpty && notifIdSiswa.isNotEmpty) {
      return activeIdSiswa == notifIdSiswa;
    }

    // 3. Fallback pencocokan nama hanya jika NISN/id_siswa tidak tersedia pada portofolio lama
    if (notifNisn.isEmpty &&
        notifIdSiswa.isEmpty &&
        activeNama.isNotEmpty &&
        activeNama != 'siswa edufolio' &&
        notifNama.isNotEmpty) {
      return activeNama == notifNama;
    }

    return false;
  }

  bool _isNotificationForActiveGuru(AppNotification n) {
    if (n.role != 'guru') return false;

    final user = AuthService.currentRole == 'Guru' ? AuthService.currentUser : null;
    final activeNip = (user?['nip']?.toString() ?? guruProfile.value.nip).trim();
    final baselineId = getGuruBaseline(activeNip);

    if (baselineId > 0) {
      final pId = n.portofolioId ?? 0;
      if (pId <= baselineId) {
        return false;
      }
    }
    return true;
  }

  /// Filter daftar portofolio pengajuan verifikasi untuk akun Guru yang sedang login.
  /// Untuk akun Guru baru (yang memiliki baselineId > 0), hanya tampilkan portofolio yang diajukan setelah akun guru tersebut dibuat.
  List<PortofolioItem> getPortofolioForActiveGuru([List<PortofolioItem>? source]) {
    final list = source ?? portofolioList.value;
    final user = AuthService.currentRole == 'Guru' ? AuthService.currentUser : null;
    final activeNip = (user?['nip']?.toString() ?? guruProfile.value.nip).trim();
    final baselineId = getGuruBaseline(activeNip);

    if (baselineId <= 0) {
      return list;
    }

    return list.where((item) {
      final pId = int.tryParse(item.id) ?? 0;
      return pId > baselineId;
    }).toList();
  }

  /// Ambil daftar notifikasi yang sudah difilter sesuai role & akun yang sedang login
  List<AppNotification> getNotificationsForRole(String role) {
    final r = role.toLowerCase();
    // Admin tidak menerima notifikasi portofolio
    if (r == 'admin') return const [];

    final userKey = _getActiveUserKey(r);

    return notifications.value.where((n) {
      if (_deletedNotificationKeys.contains('${userKey}_${n.id}')) {
        return false;
      }
      if (r == 'siswa') {
        return _isNotificationForActiveSiswa(n);
      }
      if (r == 'guru') {
        return _isNotificationForActiveGuru(n);
      }
      return false;
    }).map((n) {
      n.isRead = _readNotificationKeys.contains('${userKey}_${n.id}');
      return n;
    }).toList();
  }

  /// Hitung jumlah notifikasi belum dibaca untuk role & akun yang sedang login
  int getUnreadCountForRole(String role) {
    return getNotificationsForRole(role).where((n) => !n.isRead).length;
  }

  void refreshNotifications() {
    syncNotificationsFromPortofolio(portofolioList.value);
  }

  // CRUD METODE PORTOFOLIO DENGAN SINKRONISASI SUPABASE
  Future<void> fetchFromSupabase() async {
    if (_inFlightPortofolioFetch != null) {
      return await _inFlightPortofolioFetch!;
    }
    final future = _fetchFromSupabaseInternal();
    _inFlightPortofolioFetch = future;
    try {
      await future;
    } finally {
      if (identical(_inFlightPortofolioFetch, future)) {
        _inFlightPortofolioFetch = null;
      }
    }
  }

  Future<void> _fetchFromSupabaseInternal() async {
    isLoadingPortofolio.value = true;
    try {
      final supabaseItems = await PortofolioService.fetchAllPortofolio();
      await _ensureActiveGuruBaseline(supabaseItems);
      // Selalu gunakan data dari Supabase (jika kosong di Supabase maka kosongkan list)
      portofolioList.value = supabaseItems;
      syncNotificationsFromPortofolio(supabaseItems);
    } catch (e) {
      // Jika error / offline
    } finally {
      hasLoadedPortofolioOnce = true;
      isLoadingPortofolio.value = false;
    }
  }

  void resetSessionData() {
    portofolioList.value = [];
    notifications.value = [];
    hasLoadedPortofolioOnce = false;
    isLoadingPortofolio.value = false;
  }

  Future<void> _ensureActiveGuruBaseline(List<PortofolioItem> items) async {
    try {
      final user =
          AuthService.currentRole == 'Guru' ? AuthService.currentUser : null;
      final activeNip =
          (user?['nip']?.toString() ?? guruProfile.value.nip).trim();
      final activeIdGuru = (user?['id_guru']?.toString() ?? '').trim();

      if (activeNip.isEmpty || activeNip == '-') return;
      if (hasGuruBaseline(activeNip)) return;

      final isOriginalPrimaryGuru =
          activeIdGuru == '1' || activeNip == '12345678';
      final savedBaseline =
          await StorageService.getGuruNotifBaseline(activeNip);
      if (savedBaseline != null && savedBaseline > 0) {
        _guruBaselineByNip[activeNip] = savedBaseline;
        return;
      }

      if (!isOriginalPrimaryGuru) {
        int maxId = 0;
        for (final item in items) {
          final parsed = int.tryParse(item.id) ?? 0;
          if (parsed > 0 && parsed < 1000000000 && parsed > maxId) {
            maxId = parsed;
          }
        }
        _guruBaselineByNip[activeNip] = maxId;
        await StorageService.saveGuruNotifBaseline(activeNip, maxId);
      }
    } catch (_) {}
  }

  // SINKRONKAN NOTIFIKASI OTOMATIS DARI DATA PORTOFOLIO NYATA DI SUPABASE
  void syncNotificationsFromPortofolio(List<PortofolioItem> items) {
    final List<AppNotification> realNotifs = [];

    for (var item in items) {
      final parsedPortoId = int.tryParse(item.id);

      // 1. Notifikasi untuk Guru saja: Ketika ada siswa yang mengirim portofolio (Menunggu)
      if (item.status == 'Menunggu') {
        realNotifs.add(AppNotification(
          id: 'submit_${item.id}',
          title: 'Pengajuan Baru Masuk',
          message: '${item.namaSiswa} mengajukan portofolio "${item.judul}".',
          time: item.tanggalUnggah,
          role: 'guru',
          icon: Icons.upload_file_rounded,
          iconColor: const Color(0xFF254BD1),
          portofolioIdStr: item.id,
          portofolioId: parsedPortoId,
          targetSiswaNisn: item.nisn,
          targetSiswaId: item.idSiswa,
          targetSiswaNama: item.namaSiswa,
        ));
      } else if (item.status == 'Disetujui') {
        // 2. Notifikasi khusus untuk Siswa pemilik portofolio: Disetujui Guru
        realNotifs.add(AppNotification(
          id: 'approved_${item.id}',
          title: 'Portofolio Disetujui',
          message: 'Selamat! Portofolio "${item.judul}" telah disetujui Guru.',
          time: item.tanggalUnggah,
          role: 'siswa',
          icon: Icons.check_circle_rounded,
          iconColor: const Color(0xFF16A34A),
          portofolioIdStr: item.id,
          portofolioId: parsedPortoId,
          targetSiswaNisn: item.nisn,
          targetSiswaId: item.idSiswa,
          targetSiswaNama: item.namaSiswa,
        ));
      } else if (item.status == 'Ditolak') {
        // 3. Notifikasi khusus untuk Siswa pemilik portofolio: Ditolak / Perlu Revisi
        final reason = (item.catatan != null && item.catatan!.isNotEmpty)
            ? ' Catatan: ${item.catatan}'
            : '';
        realNotifs.add(AppNotification(
          id: 'rejected_${item.id}',
          title: 'Perlu Revisi',
          message: 'Portofolio "${item.judul}" ditolak.$reason',
          time: item.tanggalUnggah,
          role: 'siswa',
          icon: Icons.cancel_rounded,
          iconColor: const Color(0xFFDC2626),
          portofolioIdStr: item.id,
          portofolioId: parsedPortoId,
          targetSiswaNisn: item.nisn,
          targetSiswaId: item.idSiswa,
          targetSiswaNama: item.namaSiswa,
        ));
      }

      // 4. Notifikasi khusus untuk Siswa pemilik portofolio: Diberi Penilaian Bintang
      if (item.rating != null) {
        realNotifs.add(AppNotification(
          id: 'rated_${item.id}',
          title: 'Penilaian Portofolio',
          message:
              'Portofolio "${item.judul}" mendapat rating ${item.rating}/5 (${PortofolioItem.getRatingLabel(item.rating!)}).',
          time: item.tanggalUnggah,
          role: 'siswa',
          icon: Icons.star_rounded,
          iconColor: const Color(0xFF254BD1),
          portofolioIdStr: item.id,
          portofolioId: parsedPortoId,
          targetSiswaNisn: item.nisn,
          targetSiswaId: item.idSiswa,
          targetSiswaNama: item.namaSiswa,
        ));
      }
    }

    notifications.value = realNotifs;
  }

  void addPortofolio(PortofolioItem item, {bool syncToSupabase = true}) {
    portofolioList.value = [item, ...portofolioList.value];
    syncNotificationsFromPortofolio(portofolioList.value);

    // Sinkronkan ke Supabase hanya jika diminta
    if (syncToSupabase) {
      PortofolioService.tambahPortofolio(
        judul: item.judul,
        kategori: item.kategori,
        deskripsi: item.deskripsi,
        link: item.link,
        fileUrl: item.imageUrl,
        tingkat: item.tingkat,
        peran: item.peran,
        skills: item.skills,
        tanggal: item.tanggalUnggah,
      );
    }
  }

  void updateStatus(String id, String newStatus, {String? catatan, String? tanggalVerifikasi}) {
    final list = [...portofolioList.value];
    final index = list.indexWhere((element) => element.id == id);
    if (index != -1) {
      final old = list[index];
      old.status = newStatus;
      if (catatan != null) old.catatan = catatan;
      final now = DateTime.now();
      final nowFormatted =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      final finalTanggalVerifikasi = tanggalVerifikasi ?? nowFormatted;
      
      list[index] = PortofolioItem(
        id: old.id,
        judul: old.judul,
        kategori: old.kategori,
        tingkat: old.tingkat,
        tanggal: old.tanggal,
        deskripsi: old.deskripsi,
        peran: old.peran,
        skills: old.skills,
        link: old.link,
        status: newStatus,
        imageUrl: old.imageUrl,
        imageBytes: old.imageBytes,
        tanggalUnggah: old.tanggalUnggah,
        namaSiswa: old.namaSiswa,
        kelas: old.kelas,
        nisn: old.nisn,
        avatarUrl: old.avatarUrl,
        catatan: catatan ?? old.catatan,
        rating: old.rating,
        tanggalVerifikasi: finalTanggalVerifikasi,
        idSiswa: old.idSiswa,
      );

      portofolioList.value = list;
      syncNotificationsFromPortofolio(portofolioList.value);

      // Update ke tabel verifikasi di Supabase
      PortofolioService.updateStatusVerifikasi(
        idPortofolio: id,
        newStatus: newStatus,
        catatan: catatan,
        tanggalVerifikasi: finalTanggalVerifikasi,
      );
    }
  }

  Future<bool> updatePenilaian(
    String id, {
    required int rating,
    String? catatan,
  }) async {
    final safeRating = rating.clamp(0, 5);
    final list = [...portofolioList.value];
    final index = list.indexWhere((element) => element.id == id);
    if (index != -1) {
      final old = list[index];
      old.rating = safeRating;
      old.catatan = catatan;
      portofolioList.value = list;
      syncNotificationsFromPortofolio(portofolioList.value);
    }

    // Simpan penilaian (integer 0-5 & catatan teks) ke Supabase
    return await PortofolioService.simpanPenilaian(
      idPortofolio: id,
      nilai: safeRating,
      catatan: catatan,
    );
  }

  void deletePortofolio(String id) {
    portofolioList.value = portofolioList.value.where((element) => element.id != id).toList();
    syncNotificationsFromPortofolio(portofolioList.value);
  }

  void editPortofolio(PortofolioItem updatedItem) {
    final list = [...portofolioList.value];
    final index = list.indexWhere((element) => element.id == updatedItem.id);
    if (index != -1) {
      list[index] = updatedItem;
      portofolioList.value = list;
      syncNotificationsFromPortofolio(portofolioList.value);
    }
  }

  // METODE NOTIFIKASI
  void addNotification(AppNotification notif) {
    notifications.value = [notif, ...notifications.value];
  }

  void markNotificationAsRead(String id, String role) {
    final userKey = _getActiveUserKey(role);
    _readNotificationKeys.add('${userKey}_$id');
    notifications.value = [...notifications.value];
  }

  void markAllNotificationsAsRead(String role) {
    final userKey = _getActiveUserKey(role);
    for (var n in getNotificationsForRole(role)) {
      _readNotificationKeys.add('${userKey}_${n.id}');
    }
    notifications.value = [...notifications.value];
  }

  void deleteNotification(String id, {String role = 'all'}) {
    final userKey = _getActiveUserKey(role);
    _deletedNotificationKeys.add('${userKey}_$id');
    notifications.value = [...notifications.value];
  }

  void clearAllNotifications(String role) {
    final userKey = _getActiveUserKey(role);
    for (var n in getNotificationsForRole(role)) {
      _deletedNotificationKeys.add('${userKey}_${n.id}');
    }
    notifications.value = [...notifications.value];
  }
}
