import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../services/portofolio_service.dart';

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
  final String role; // 'all', 'siswa', 'guru', 'admin'
  final IconData icon;
  final Color iconColor;

  String get roleTarget => role;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    this.isRead = false,
    this.role = 'all',
    this.icon = Icons.notifications_rounded,
    this.iconColor = const Color(0xFF254BD1),
  });
}

class PortofolioDataStore {
  static const String defaultAvatar = PortofolioItem.defaultAvatar;
  static final PortofolioDataStore _instance = PortofolioDataStore._internal();
  factory PortofolioDataStore() => _instance;
  PortofolioDataStore._internal();

  final ValueNotifier<List<PortofolioItem>> portofolioList =
      ValueNotifier<List<PortofolioItem>>([]);

  final ValueNotifier<SiswaProfile> profile =
      ValueNotifier<SiswaProfile>(SiswaProfile());

  final ValueNotifier<GuruProfile> guruProfile =
      ValueNotifier<GuruProfile>(GuruProfile());

  final ValueNotifier<AdminProfile> adminProfile =
      ValueNotifier<AdminProfile>(AdminProfile());

  // NOTIFIKASI TERSINKRONISASI (BERSIH DARI DATA DUMMY)
  final ValueNotifier<List<AppNotification>> notifications =
      ValueNotifier<List<AppNotification>>([]);

  // CRUD METODE PORTOFOLIO DENGAN SINKRONISASI SUPABASE
  Future<void> fetchFromSupabase() async {
    try {
      final supabaseItems = await PortofolioService.fetchAllPortofolio();
      // Selalu gunakan data dari Supabase (jika kosong di Supabase maka kosongkan list)
      portofolioList.value = supabaseItems;
      syncNotificationsFromPortofolio(supabaseItems);
    } catch (e) {
      // Jika error / offline
    }
  }

  // SINKRONKAN NOTIFIKASI OTOMATIS DARI DATA PORTOFOLIO NYATA DI SUPABASE
  void syncNotificationsFromPortofolio(List<PortofolioItem> items) {
    final List<AppNotification> realNotifs = [];

    for (var item in items) {
      // 1. Notifikasi untuk Guru & Admin: Pengajuan Portofolio Siswa
      if (item.status == 'Menunggu') {
        realNotifs.add(AppNotification(
          id: 'submit_${item.id}',
          title: 'Pengajuan Baru Masuk',
          message: '${item.namaSiswa} mengajukan portofolio "${item.judul}".',
          time: item.tanggalUnggah,
          role: 'guru',
          icon: Icons.upload_file_rounded,
          iconColor: const Color(0xFF254BD1),
        ));
      } else if (item.status == 'Disetujui') {
        // 2. Notifikasi untuk Siswa: Disetujui
        realNotifs.add(AppNotification(
          id: 'approved_${item.id}',
          title: 'Portofolio Disetujui',
          message: 'Selamat! Portofolio "${item.judul}" telah disetujui Guru.',
          time: item.tanggalUnggah,
          role: 'siswa',
          icon: Icons.check_circle_rounded,
          iconColor: const Color(0xFF16A34A),
        ));
      } else if (item.status == 'Ditolak') {
        // 3. Notifikasi untuk Siswa: Ditolak / Perlu Revisi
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
        ));
      }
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
        ));
      }
    }

    notifications.value = realNotifs;
  }

  void addPortofolio(PortofolioItem item, {bool syncToSupabase = true}) {
    portofolioList.value = [item, ...portofolioList.value];

    // Tambahkan notifikasi otomatis untuk Guru & Admin
    addNotification(AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'Pengajuan Baru Masuk',
      message: '${item.namaSiswa} mengajukan portofolio "${item.judul}".',
      time: 'Baru saja',
      role: 'all',
      icon: Icons.upload_file_rounded,
      iconColor: const Color(0xFF254BD1),
    ));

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

  void updateStatus(String id, String newStatus, {String? catatan}) {
    final list = [...portofolioList.value];
    final index = list.indexWhere((element) => element.id == id);
    if (index != -1) {
      final old = list[index];
      old.status = newStatus;
      if (catatan != null) old.catatan = catatan;
      portofolioList.value = list;

      // Tambahkan notifikasi untuk siswa
      addNotification(AppNotification(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: newStatus == 'Disetujui' ? 'Portofolio Disetujui' : 'Portofolio Ditolak',
        message: 'Portofolio "${old.judul}" telah $newStatus oleh guru verifikator.',
        time: 'Baru saja',
        role: 'all',
        icon: newStatus == 'Disetujui' ? Icons.check_circle_rounded : Icons.cancel_rounded,
        iconColor: newStatus == 'Disetujui' ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
      ));

      // Update ke tabel verifikasi di Supabase
      PortofolioService.updateStatusVerifikasi(
        idPortofolio: id,
        newStatus: newStatus,
        catatan: catatan,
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

      addNotification(AppNotification(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: 'Penilaian Diterima',
        message:
            'Guru memberikan rating $safeRating/5 (${PortofolioItem.getRatingLabel(safeRating)}) pada portofolio "${old.judul}".',
        time: 'Baru saja',
        role: 'siswa',
        icon: Icons.star_rounded,
        iconColor: const Color(0xFF254BD1),
      ));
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
  }

  void editPortofolio(PortofolioItem updatedItem) {
    final list = [...portofolioList.value];
    final index = list.indexWhere((element) => element.id == updatedItem.id);
    if (index != -1) {
      list[index] = updatedItem;
      portofolioList.value = list;
    }
  }

  // METODE NOTIFIKASI
  void addNotification(AppNotification notif) {
    notifications.value = [notif, ...notifications.value];
  }

  void markAllNotificationsAsRead(String role) {
    final list = [...notifications.value];
    for (var n in list) {
      if (role == 'all' || n.role == 'all' || n.role == role) {
        n.isRead = true;
      }
    }
    notifications.value = list;
  }

  void deleteNotification(String id) {
    notifications.value = notifications.value.where((n) => n.id != id).toList();
  }

  void clearAllNotifications(String role) {
    notifications.value = notifications.value.where((n) {
      if (role == 'all') return false;
      return n.role != 'all' && n.role != role;
    }).toList();
  }
}
