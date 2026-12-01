import 'package:supabase_flutter/supabase_flutter.dart';
import '../screens/siswa/portofolio_data.dart';
import 'portofolio_service.dart';
import 'storage_service.dart';

class MasterDataService {
  static SupabaseClient get supabase => Supabase.instance.client;

  static List<Map<String, dynamic>> cachedGuru = [];
  static List<Map<String, dynamic>> cachedSiswa = [];
  static List<Map<String, dynamic>> cachedKategori = [];
  static List<String> cachedNamaKategori = [];

  static Future<List<Map<String, dynamic>>>? _inFlightGuruFetch;
  static Future<List<Map<String, dynamic>>>? _inFlightSiswaFetch;
  static Future<List<Map<String, dynamic>>>? _inFlightKategoriFetch;

  static void clearCache() {
    cachedGuru = [];
    cachedSiswa = [];
    cachedKategori = [];
    cachedNamaKategori = [];
  }

  // ==========================================
  // GURU CRUD (TABEL: guru)
  // ==========================================

  // 1. Ambil Semua Data Guru (diurutkan sesuai abjad A-Z)
  static Future<List<Map<String, dynamic>>> getDaftarGuru() async {
    if (_inFlightGuruFetch != null) {
      return await _inFlightGuruFetch!;
    }
    final future = _fetchDaftarGuruInternal();
    _inFlightGuruFetch = future;
    try {
      return await future;
    } finally {
      if (identical(_inFlightGuruFetch, future)) {
        _inFlightGuruFetch = null;
      }
    }
  }

  static Future<List<Map<String, dynamic>>> _fetchDaftarGuruInternal() async {
    try {
      dynamic res;
      try {
        res = await supabase
            .from('guru')
            .select()
            .order('nama_guru', ascending: true);
      } catch (_) {
        try {
          res = await supabase
              .from('guru')
              .select()
              .order('nip', ascending: true);
        } catch (_) {
          res = await supabase
              .from('guru')
              .select()
              .order('id_guru', ascending: false);
        }
      }

      final avatarMap = await StorageService.getAllAvatarUrlsMap();
      final List<Map<String, dynamic>> list = [];
      for (var item in (res as List)) {
        final idStr = item['id_guru']?.toString() ?? '';
        final nipStr = item['nip']?.toString() ?? '';
        final dbAvatar = item['foto_profil'] ?? item['avatar_url'];
        final resolvedAvatar = (dbAvatar != null && dbAvatar.toString().startsWith('http'))
            ? dbAvatar.toString()
            : (avatarMap['guru_$nipStr'] ?? avatarMap['guru_$idStr']);

        list.add({
          'id': item['nip'] ?? item['id_guru'],
          'nip': item['nip'] ?? '',
          'id_guru': item['id_guru'],
          'nama': item['nama_guru'] ?? '',
          'bidang': item['bidang_mengajar'] ?? 'Umum',
          'email': item['email'] ?? '',
          'password': item['password'] ?? '',
          'jenis_kelamin': item['jenis_kelamin']?.toString() ?? '',
          'gender': item['jenis_kelamin']?.toString() ?? '',
          'telepon': item['no_telepon']?.toString() ?? '',
          'aktif': (item['aktif'] as bool?) ?? true,
          'avatarUrl': resolvedAvatar,
        });
      }
      list.sort(
        (a, b) => (a['nama'] ?? '')
            .toString()
            .trim()
            .toLowerCase()
            .compareTo((b['nama'] ?? '').toString().trim().toLowerCase()),
      );
      cachedGuru = list;
      return list;
    } catch (e) {
      return cachedGuru;
    }
  }

  // 2. Tambah Guru Baru
  static Future<Map<String, dynamic>> tambahGuru({
    required String nama,
    required String nip,
    required String email,
    required String password,
    required String bidang,
    String? jenisKelamin,
    String? noTelepon,
  }) async {
    try {
      final cleanNip = nip.trim();
      final cleanEmail = email.trim();

      // 1. Validasi Keunikan NIP & Email sebelum insert
      try {
        final existingByNip = await supabase
            .from('guru')
            .select('nip, email')
            .eq('nip', cleanNip)
            .maybeSingle();

        if (existingByNip != null) {
          return {
            'success': false,
            'message': 'NIP "$cleanNip" sudah terdaftar pada akun guru lain!',
          };
        }

        if (cleanEmail.isNotEmpty) {
          final existingByEmail = await supabase
              .from('guru')
              .select('nip, email')
              .ilike('email', cleanEmail)
              .maybeSingle();

          if (existingByEmail != null) {
            return {
              'success': false,
              'message': 'Email "$cleanEmail" sudah terdaftar pada akun guru lain!',
            };
          }
        }
      } catch (_) {
        // Lanjutkan jika query check mengalami kendala RLS
      }

      final baseData = <String, dynamic>{
        'nama_guru': nama.trim(),
        'nip': cleanNip,
        'email': cleanEmail,
        'password': password,
        'bidang_mengajar': bidang,
        if (jenisKelamin != null && jenisKelamin.trim().isNotEmpty)
          'jenis_kelamin': jenisKelamin.trim(),
        if (noTelepon != null && noTelepon.trim().isNotEmpty)
          'no_telepon': noTelepon.trim(),
      };

      Map<String, dynamic>? res;
      try {
        res = await supabase.from('guru').insert(baseData).select().maybeSingle();
      } catch (insertErr) {
        final errStr = insertErr.toString();
        // Cek jika terjadi error duplikasi data / unique constraint violation
        if (errStr.contains('23505') ||
            errStr.contains('unique') ||
            errStr.contains('duplicate key') ||
            errStr.contains('already exists')) {
          if (errStr.contains('nip') || errStr.contains('guru_pkey')) {
            return {
              'success': false,
              'message': 'NIP "$cleanNip" sudah terdaftar pada akun guru lain!',
            };
          }
          if (errStr.contains('email')) {
            return {
              'success': false,
              'message': 'Email "$cleanEmail" sudah terdaftar pada akun guru lain!',
            };
          }
          return {
            'success': false,
            'message': 'NIP "$cleanNip" sudah terdaftar pada akun guru lain!',
          };
        }

        // Jika id_guru wajib diisi manual karena tidak auto-increment (23502)
        if (errStr.contains('23502') && errStr.contains('id_guru')) {
          final lastRow = await supabase
              .from('guru')
              .select('id_guru')
              .order('id_guru', ascending: false)
              .limit(1)
              .maybeSingle();
          final nextId = ((lastRow?['id_guru'] as num?)?.toInt() ?? 0) + 1;
          baseData['id_guru'] = nextId;
          res = await supabase.from('guru').insert(baseData).select().maybeSingle();
        } else if (errStr.contains('jenis_kelamin') || errStr.contains('PGRST204')) {
          // Jika kolom jenis_kelamin atau no_telepon belum ada di tabel guru
          baseData.remove('jenis_kelamin');
          baseData.remove('no_telepon');
          try {
            res = await supabase.from('guru').insert(baseData).select().maybeSingle();
          } catch (retryErr) {
            final retryErrStr = retryErr.toString();
            if (retryErrStr.contains('23505') ||
                retryErrStr.contains('unique') ||
                retryErrStr.contains('duplicate key')) {
              return {
                'success': false,
                'message': 'NIP "$cleanNip" sudah terdaftar pada akun guru lain!',
              };
            }
            rethrow;
          }
        } else {
          rethrow;
        }
      }

      final resultData = res ?? Map<String, dynamic>.from(baseData);
      cachedGuru = [];

      // Catat baseline ID portofolio tertinggi saat akun guru baru dibuat
      // agar notifikasi guru baru dimulai dari kosong
      try {
        int maxPortoId = await PortofolioService.getMaxPortofolioId();
        final storeMax = PortofolioDataStore().currentMaxPortofolioId;
        if (storeMax > maxPortoId) maxPortoId = storeMax;
        PortofolioDataStore().setGuruBaseline(cleanNip, maxPortoId);
        await StorageService.saveGuruNotifBaseline(cleanNip, maxPortoId);
      } catch (_) {}

      return {
        'success': true,
        'data': {
          'id': resultData['nip'] ?? resultData['id_guru'] ?? cleanNip,
          'nama': resultData['nama_guru'] ?? nama,
          'bidang': resultData['bidang_mengajar'] ?? bidang,
          'email': resultData['email'] ?? cleanEmail,
          'nip': resultData['nip'] ?? cleanNip,
          'password': resultData['password'] ?? password,
        }
      };
    } catch (e) {
      final errStr = e.toString();
      if (errStr.contains('23505') ||
          errStr.contains('unique') ||
          errStr.contains('duplicate key') ||
          errStr.contains('already exists')) {
        return {
          'success': false,
          'message': 'NIP "$nip" sudah terdaftar pada akun guru lain!',
        };
      }
      return {'success': false, 'message': e.toString()};
    }
  }

  // 3. Update Data Guru (Prioritaskan NIP sebagai Primary Key baru)
  static Future<bool> updateGuru({
    required dynamic id,
    required String nama,
    required String nip,
    required String email,
    required String bidang,
    String? password,
    String? avatarUrl,
  }) async {
    try {
      final baseData = {
        'nama_guru': nama,
        'nip': nip,
        'email': email,
        'bidang_mengajar': bidang,
        if (password != null && password.isNotEmpty) 'password': password,
      };

      // Prioritas query menggunakan nip
      final targetKey = (nip.isNotEmpty) ? 'nip' : (id.toString().length > 5 ? 'nip' : 'id_guru');
      final targetVal = (targetKey == 'nip') ? nip : id;

      if (avatarUrl != null) {
        try {
          await supabase.from('guru').update({...baseData, 'foto_profil': avatarUrl}).eq(targetKey, targetVal);
        } catch (_) {
          await supabase.from('guru').update(baseData).eq(targetKey, targetVal);
        }
      } else {
        await supabase.from('guru').update(baseData).eq(targetKey, targetVal);
      }
      cachedGuru = [];
      return true;
    } catch (e) {
      // Fallback jika id_guru digunakan
      try {
        await supabase.from('guru').update({
          'nama_guru': nama,
          'nip': nip,
          'email': email,
          'bidang_mengajar': bidang,
          if (password != null && password.isNotEmpty) 'password': password,
        }).eq('id_guru', id);
        return true;
      } catch (_) {
        return false;
      }
    }
  }

  // 4. Hapus Guru (Prioritaskan NIP sebagai Primary Key baru)
  static Future<bool> hapusGuru(dynamic id) async {
    try {
      final idStr = id.toString();
      // Jika formatnya menyerupai NIP (angka panjang) coba hapus via nip dulu
      if (idStr.length > 5) {
        try {
          await supabase.from('guru').delete().eq('nip', idStr);
          cachedGuru = [];
          return true;
        } catch (_) {}
      }

      await supabase.from('guru').delete().eq('id_guru', id);
      cachedGuru = [];
      return true;
    } catch (e) {
      try {
        await supabase.from('guru').delete().eq('nip', id.toString());
        cachedGuru = [];
        return true;
      } catch (_) {
        return false;
      }
    }
  }

  // ==========================================
  // SISWA CRUD (TABEL: siswa)
  // ==========================================

  // 1. Ambil Semua Data Siswa (diurutkan sesuai abjad A-Z)
  static Future<List<Map<String, dynamic>>> getDaftarSiswa() async {
    if (_inFlightSiswaFetch != null) {
      return await _inFlightSiswaFetch!;
    }
    final future = _fetchDaftarSiswaInternal();
    _inFlightSiswaFetch = future;
    try {
      return await future;
    } finally {
      if (identical(_inFlightSiswaFetch, future)) {
        _inFlightSiswaFetch = null;
      }
    }
  }

  static Future<List<Map<String, dynamic>>> _fetchDaftarSiswaInternal() async {
    try {
      dynamic res;
      try {
        res = await supabase
            .from('siswa')
            .select()
            .order('nama_siswa', ascending: true);
      } catch (_) {
        try {
          res = await supabase
              .from('siswa')
              .select()
              .order('nisn', ascending: true);
        } catch (_) {
          res = await supabase
              .from('siswa')
              .select()
              .order('id_siswa', ascending: false);
        }
      }

      final avatarMap = await StorageService.getAllAvatarUrlsMap();
      final List<Map<String, dynamic>> list = [];
      for (var item in (res as List)) {
        final idStr = item['id_siswa']?.toString() ?? '';
        final nisnStr = item['nisn']?.toString() ?? '';
        final dbAvatar = item['foto_profil'] ?? item['avatar_url'];
        final resolvedAvatar = (dbAvatar != null && dbAvatar.toString().startsWith('http'))
            ? dbAvatar.toString()
            : (avatarMap['siswa_$nisnStr'] ?? avatarMap['siswa_$idStr']);

        list.add({
          'id': item['nisn'] ?? item['id_siswa'],
          'nisn': item['nisn'] ?? '',
          'id_siswa': item['id_siswa'],
          'nama': item['nama_siswa'] ?? '',
          'email': item['email'] ?? '',
          'kelas': item['kelas'] ?? 'X RPL A',
          'jurusan': item['jurusan'] ?? 'RPL',
          'angkatan': item['tahun_ajaran'] ?? '2024',
          'no_telepon': item['no_telepon']?.toString() ?? '',
          'telepon': item['no_telepon']?.toString() ?? '',
          'jenis_kelamin': item['jenis_kelamin']?.toString() ?? '',
          'gender': item['jenis_kelamin']?.toString() ?? '',
          'password': item['password'] ?? '',
          'username': item['username'] ?? '',
          'avatar': (item['jenis_kelamin']?.toString().toLowerCase() == 'perempuan') ? 0 : 1,
          'avatarUrl': resolvedAvatar,
        });
      }
      list.sort(
        (a, b) => (a['nama'] ?? '')
            .toString()
            .trim()
            .toLowerCase()
            .compareTo((b['nama'] ?? '').toString().trim().toLowerCase()),
      );
      cachedSiswa = list;
      return list;
    } catch (e) {
      return cachedSiswa;
    }
  }

  // 2. Tambah Siswa Baru
  static Future<Map<String, dynamic>> tambahSiswa({
    required String nama,
    required String nisn,
    required String email,
    required String password,
    required String kelas,
    required String jurusan,
    String? angkatan,
    String? jenisKelamin,
    String? noTelepon,
    String username = '',
  }) async {
    try {
      final cleanNisn = nisn.trim();
      final cleanEmail = email.trim();

      // 1. Validasi Keunikan NISN & Email sebelum insert
      try {
        final queryOr = cleanEmail.isNotEmpty
            ? 'nisn.eq.$cleanNisn,email.eq.$cleanEmail'
            : 'nisn.eq.$cleanNisn';

        final existing = await supabase
            .from('siswa')
            .select('nisn, email')
            .or(queryOr)
            .maybeSingle();

        if (existing != null) {
          if (existing['nisn']?.toString().trim() == cleanNisn) {
            return {
              'success': false,
              'message': 'NISN "$cleanNisn" sudah terdaftar pada akun siswa lain!',
            };
          }
          if (cleanEmail.isNotEmpty &&
              existing['email']?.toString().trim().toLowerCase() == cleanEmail.toLowerCase()) {
            return {
              'success': false,
              'message': 'Email "$cleanEmail" sudah terdaftar pada akun siswa lain!',
            };
          }
        }
      } catch (_) {
        // Lanjutkan jika query check mengalami kendala RLS
      }

      final data = <String, dynamic>{
        'nama_siswa': nama.trim(),
        'nisn': cleanNisn,
        'email': cleanEmail,
        'password': password,
        'kelas': kelas,
        'jurusan': jurusan,
        if (angkatan != null && angkatan.trim().isNotEmpty)
          'tahun_ajaran': angkatan.trim(),
        if (jenisKelamin != null && jenisKelamin.trim().isNotEmpty)
          'jenis_kelamin': jenisKelamin.trim(),
        if (noTelepon != null && noTelepon.trim().isNotEmpty)
          'no_telepon': noTelepon.trim(),
      };
      if (username.trim().isNotEmpty) {
        data['username'] = username.trim();
      }

      Map<String, dynamic>? res;
      try {
        res = await supabase.from('siswa').insert(data).select().maybeSingle();
      } catch (e) {
        final errStr = e.toString();
        if (errStr.contains('23505') || errStr.contains('unique') || errStr.contains('duplicate key')) {
          if (errStr.contains('nisn')) {
            return {
              'success': false,
              'message': 'NISN "$cleanNisn" sudah terdaftar pada akun siswa lain!',
            };
          }
          return {
            'success': false,
            'message': 'Data NISN atau Email sudah digunakan!',
          };
        }

        if (errStr.contains('23502') && errStr.contains('id_siswa')) {
          final lastRow = await supabase
              .from('siswa')
              .select('id_siswa')
              .order('id_siswa', ascending: false)
              .limit(1)
              .maybeSingle();
          final nextId = ((lastRow?['id_siswa'] as num?)?.toInt() ?? 0) + 1;
          data['id_siswa'] = nextId;
          res = await supabase.from('siswa').insert(data).select().maybeSingle();
        } else if (data.containsKey('username')) {
          data.remove('username');
          res = await supabase.from('siswa').insert(data).select().maybeSingle();
        } else {
          rethrow;
        }
      }

      final resultData = res ?? Map<String, dynamic>.from(data);
      cachedSiswa = [];

      return {
        'success': true,
        'data': {
          'id': resultData['nisn'] ?? resultData['id_siswa'] ?? cleanNisn,
          'nama': resultData['nama_siswa'] ?? nama,
          'nisn': resultData['nisn'] ?? cleanNisn,
          'email': resultData['email'] ?? cleanEmail,
          'kelas': resultData['kelas'] ?? kelas,
          'jurusan': resultData['jurusan'] ?? jurusan,
          'angkatan': resultData['tahun_ajaran'] ?? angkatan,
        }
      };
    } catch (e) {
      final errStr = e.toString();
      if (errStr.contains('23505') || errStr.contains('unique') || errStr.contains('duplicate key')) {
        return {
          'success': false,
          'message': 'NISN "$nisn" sudah terdaftar pada akun siswa lain!',
        };
      }
      return {'success': false, 'message': e.toString()};
    }
  }

  // 3. Update Data Siswa (Prioritaskan NISN sebagai Primary Key baru)
  static Future<bool> updateSiswa({
    required dynamic id,
    required String nama,
    required String nisn,
    required String email,
    required String kelas,
    required String jurusan,
    String? angkatan,
    String? password,
    String? avatarUrl,
  }) async {
    try {
      final baseData = {
        'nama_siswa': nama,
        'nisn': nisn,
        'email': email,
        'kelas': kelas,
        'jurusan': jurusan,
        if (angkatan != null) 'tahun_ajaran': angkatan,
        if (password != null && password.isNotEmpty) 'password': password,
      };

      final targetKey = (nisn.isNotEmpty) ? 'nisn' : (id.toString().length > 5 ? 'nisn' : 'id_siswa');
      final targetVal = (targetKey == 'nisn') ? nisn : id;

      if (avatarUrl != null) {
        try {
          await supabase.from('siswa').update({...baseData, 'foto_profil': avatarUrl}).eq(targetKey, targetVal);
        } catch (_) {
          await supabase.from('siswa').update(baseData).eq(targetKey, targetVal);
        }
      } else {
        await supabase.from('siswa').update(baseData).eq(targetKey, targetVal);
      }
      cachedSiswa = [];
      return true;
    } catch (e) {
      try {
        await supabase.from('siswa').update({
          'nama_siswa': nama,
          'nisn': nisn,
          'email': email,
          'kelas': kelas,
          'jurusan': jurusan,
          if (angkatan != null) 'tahun_ajaran': angkatan,
          if (password != null && password.isNotEmpty) 'password': password,
        }).eq('id_siswa', id);
        return true;
      } catch (_) {
        return false;
      }
    }
  }

  // 4. Hapus Siswa (Prioritaskan NISN sebagai Primary Key baru)
  static Future<bool> hapusSiswa(dynamic id) async {
    try {
      final idStr = id.toString();
      if (idStr.length > 5) {
        try {
          await supabase.from('siswa').delete().eq('nisn', idStr);
          cachedSiswa = [];
          return true;
        } catch (_) {}
      }

      await supabase.from('siswa').delete().eq('id_siswa', id);
      cachedSiswa = [];
      return true;
    } catch (e) {
      try {
        await supabase.from('siswa').delete().eq('nisn', id.toString());
        cachedSiswa = [];
        return true;
      } catch (_) {
        return false;
      }
    }
  }

  // ==========================================
  // KATEGORI CRUD (TABEL: kategori)
  // ==========================================

  // 1. Ambil Semua Kategori beserta jumlah portofolionya
  static Future<List<Map<String, dynamic>>> getDaftarKategori() async {
    if (_inFlightKategoriFetch != null) {
      return await _inFlightKategoriFetch!;
    }
    final future = _fetchDaftarKategoriInternal();
    _inFlightKategoriFetch = future;
    try {
      return await future;
    } finally {
      if (identical(_inFlightKategoriFetch, future)) {
        _inFlightKategoriFetch = null;
      }
    }
  }

  static Future<List<Map<String, dynamic>>> _fetchDaftarKategoriInternal() async {
    try {
      dynamic res;
      try {
        res = await supabase
            .from('kategori')
            .select('id_kategori, nama_kategori, portofolio_siswa(id_portofolio)')
            .order('id_kategori', ascending: true);
      } catch (_) {
        res = await supabase
            .from('kategori')
            .select('id_kategori, nama_kategori')
            .order('id_kategori', ascending: true);
      }

      final List<Map<String, dynamic>> list = [];
      final List<String> names = [];
      final Set<String> seen = {};
      for (var row in (res as List)) {
        int count = 0;
        if (row['portofolio_siswa'] != null && row['portofolio_siswa'] is List) {
          count = (row['portofolio_siswa'] as List).length;
        }
        final nama = (row['nama_kategori'] ?? '').toString();
        list.add({
          'id': row['id_kategori'],
          'nama': nama,
          'jumlah': '$count data',
          'count': count,
        });
        final clean = nama.trim();
        if (clean.isNotEmpty && seen.add(clean.toLowerCase())) {
          names.add(clean);
        }
      }
      cachedKategori = list;
      if (names.isNotEmpty) cachedNamaKategori = names;
      return list;
    } catch (e) {
      return cachedKategori;
    }
  }

  // 1b. Ambil daftar nama kategori dari tabel kategori Supabase (untuk dropdown)
  static Future<List<String>> getNamaKategoriList() async {
    try {
      final res = await supabase
          .from('kategori')
          .select('nama_kategori')
          .order('id_kategori', ascending: true);

      final List<String> names = [];
      final Set<String> seen = {};
      for (var row in (res as List)) {
        final nama = (row['nama_kategori'] ?? '').toString().trim();
        if (nama.isNotEmpty && seen.add(nama.toLowerCase())) {
          names.add(nama);
        }
      }
      if (names.isNotEmpty) cachedNamaKategori = names;
      return names;
    } catch (e) {
      return cachedNamaKategori;
    }
  }

  // 2. Tambah Kategori Baru
  static Future<Map<String, dynamic>> tambahKategori(String nama) async {
    try {
      final res = await supabase.from('kategori').insert({
        'nama_kategori': nama.trim(),
      }).select().single();
      cachedKategori = [];
      cachedNamaKategori = [];

      return {
        'success': true,
        'data': {
          'id': res['id_kategori'],
          'nama': res['nama_kategori'],
          'jumlah': '0 data',
          'count': 0,
        }
      };
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // 3. Update Kategori
  static Future<bool> updateKategori(dynamic id, String namaBaru) async {
    try {
      await supabase.from('kategori').update({
        'nama_kategori': namaBaru.trim(),
      }).eq('id_kategori', id);
      cachedKategori = [];
      cachedNamaKategori = [];
      return true;
    } catch (e) {
      return false;
    }
  }

  // 4. Hapus Kategori
  static Future<bool> hapusKategori(dynamic id) async {
    try {
      await supabase.from('kategori').delete().eq('id_kategori', id);
      cachedKategori = [];
      cachedNamaKategori = [];
      return true;
    } catch (e) {
      return false;
    }
  }

  // ==========================================
  // HELPER STATISTIK DENGAN FILTER WAKTU SUPABASE
  // ==========================================

  /// Memfilter daftar record berdasarkan periode tanggal upload/created_at
  static bool matchFilterPeriode(DateTime? date, String period) {
    if (period == 'All' || period == 'Semua') return true;
    if (date == null) return false;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(date.year, date.month, date.day);

    switch (period) {
      case 'Today':
      case 'Hari Ini':
        return targetDate.isAtSameMomentAs(today);
      case 'Yesterday':
      case 'Kemarin':
        final yesterday = today.subtract(const Duration(days: 1));
        return targetDate.isAtSameMomentAs(yesterday);
      case 'This Week':
      case 'Minggu Ini':
        // Awal minggu (Senin)
        final weekday = now.weekday; // 1 = Monday
        final startOfWeek = today.subtract(Duration(days: weekday - 1));
        final endOfWeek = startOfWeek.add(const Duration(days: 7));
        return !targetDate.isBefore(startOfWeek) && targetDate.isBefore(endOfWeek);
      case 'Last Week':
      case 'Minggu Lalu':
        final weekday = now.weekday;
        final startOfLastWeek = today.subtract(Duration(days: weekday + 6));
        final endOfLastWeek = startOfLastWeek.add(const Duration(days: 7));
        return !targetDate.isBefore(startOfLastWeek) && targetDate.isBefore(endOfLastWeek);
      case 'This Month':
      case 'Bulan Ini':
        return date.year == now.year && date.month == now.month;
      case 'Last Month':
      case 'Bulan Lalu':
        final prevMonth = now.month == 1 ? 12 : now.month - 1;
        final prevYear = now.month == 1 ? now.year - 1 : now.year;
        return date.year == prevYear && date.month == prevMonth;
      case 'This Year':
      case 'Tahun Ini':
        return date.year == now.year;
      case 'Last Year':
      case 'Tahun Lalu':
        return date.year == now.year - 1;
      default:
        return true;
    }
  }

  /// Helper untuk mem-parsing berbagai format tanggal string (dd/MM/yyyy atau yyyy-MM-dd, termasuk yang memiliki jam)
  static DateTime? parseTanggalString(String? tglStr) {
    if (tglStr == null || tglStr.trim().isEmpty) return null;
    final clean = tglStr.trim();

    // Cek format dd/MM/yyyy atau dd/MM/yyyy HH:mm
    final dateToken = clean.split(' ').first;
    final slashParts = dateToken.split('/');
    if (slashParts.length == 3) {
      final d = int.tryParse(slashParts[0]);
      final m = int.tryParse(slashParts[1]);
      final y = int.tryParse(slashParts[2]);
      if (d != null && m != null && y != null) {
        return DateTime(y, m, d);
      }
    }

    // Cek format ISO yyyy-MM-dd, yyyy-MM-dd HH:mm, atau yyyy-MM-ddTHH:mm:ss
    final parsed = DateTime.tryParse(clean);
    if (parsed != null) return parsed;

    final parsedDateOnly = DateTime.tryParse(dateToken);
    if (parsedDateOnly != null) return parsedDateOnly;

    // Jika berupa tahun saja "2025"
    if (clean.length == 4 && int.tryParse(clean) != null) {
      return DateTime(int.parse(clean), 1, 1);
    }

    return null;
  }
}
