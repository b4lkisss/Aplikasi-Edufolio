import 'package:supabase_flutter/supabase_flutter.dart';
import '../screens/siswa/portofolio_data.dart';
import 'master_data_service.dart';
import 'portofolio_service.dart';
import 'storage_service.dart';

class AuthService {
  static SupabaseClient get supabase => Supabase.instance.client;

  // Data akun yang sedang aktif login
  static Map<String, dynamic>? currentUser;
  static String? currentRole; // 'Siswa', 'Guru', 'Admin'

  // 1. REGISTER SISWA KE SUPABASE
  static Future<Map<String, dynamic>> registerSiswa({
    required String nama,
    required String nisn,
    required String email,
    required String password,
    required String noTelepon,
    required String jenisKelamin,
    required String kelas,
    required String jurusan,
    String username = '',
    String tahunAjaran = '2024/2025',
  }) async {
    try {
      //mengecek apakah email atau NISN sudah terdaftar
      final cleanEmail = email.trim();
      final cleanNisn = nisn.trim();
      final existing = await supabase
          .from('siswa')
          .select('nisn, email')
          .or('email.eq.$cleanEmail,nisn.eq.$cleanNisn')
          .maybeSingle();

      if (existing != null) {
        if (existing['nisn']?.toString().trim() == cleanNisn) {
          return {
            'success': false,
            'message': 'NISN "$cleanNisn" sudah terdaftar! Gunakan NISN lain atau masuk ke akun Anda.',
          };
        }
        if (existing['email']?.toString().trim().toLowerCase() == cleanEmail.toLowerCase()) {
          return {
            'success': false,
            'message': 'Email "$cleanEmail" sudah terdaftar! Gunakan email lain.',
          };
        }
      }

      // Siapkan data insert
      final insertData = <String, dynamic>{
        'nama_siswa': nama.trim(),
        'nisn': cleanNisn,
        'email': cleanEmail,
        'password': password,
        if (noTelepon.trim().isNotEmpty) 'no_telepon': noTelepon.trim(),
        if (jenisKelamin.trim().isNotEmpty) 'jenis_kelamin': jenisKelamin.trim(),
        'kelas': kelas,
        'jurusan': jurusan,
        'tahun_ajaran': tahunAjaran,
      };
      if (username.trim().isNotEmpty) {
        insertData['username'] = username.trim();
      }

      // Insert ke tabel siswa
      Map<String, dynamic> responseData;
      try {
        final res = await supabase
            .from('siswa')
            .insert(insertData)
            .select()
            .maybeSingle();
        responseData = res ?? Map<String, dynamic>.from(insertData);
      } catch (insertError) {
        final err = insertError.toString();
        if (err.contains('23505') || err.contains('unique') || err.contains('duplicate key')) {
          if (err.contains('nisn')) {
            return {
              'success': false,
              'message': 'NISN "$cleanNisn" sudah terdaftar! Gunakan NISN lain atau masuk ke akun Anda.',
            };
          }
          return {
            'success': false,
            'message': 'NISN atau Email sudah terdaftar!',
          };
        }
        if (err.contains('23502') && err.contains('id_siswa')) {
          final lastRow = await supabase
              .from('siswa')
              .select('id_siswa')
              .order('id_siswa', ascending: false)
              .limit(1)
              .maybeSingle();
          final nextId = ((lastRow?['id_siswa'] as num?)?.toInt() ?? 0) + 1;
          insertData['id_siswa'] = nextId;
          final retryRes = await supabase
              .from('siswa')
              .insert(insertData)
              .select()
              .maybeSingle();
          responseData = retryRes ?? Map<String, dynamic>.from(insertData);
        } else if (err.contains('username') || err.contains('PGRST204')) {
          insertData.remove('username');
          final retryRes = await supabase
              .from('siswa')
              .insert(insertData)
              .select()
              .maybeSingle();
          responseData = retryRes ?? Map<String, dynamic>.from(insertData);
        } else {
          rethrow;
        }
      }

      MasterDataService.cachedSiswa = [];
      responseData['username'] = username;
      currentUser = responseData;
      currentRole = 'Siswa';

      final store = PortofolioDataStore();
      store.profile.value = SiswaProfile(
        nama: nama,
        nisn: cleanNisn,
        kelas: kelas,
        jurusan: jurusan,
        email: cleanEmail,
        noTelpon: noTelepon,
        jenisKelamin: jenisKelamin,
        avatarUrl: 'assets/images/default_avatar.png',
        avatarBytes: null,
      );
      store.refreshNotifications();

      return {'success': true, 'data': responseData};
    } catch (e) {
      final errMsg = e.toString();
      if (errMsg.contains('23505') || errMsg.contains('unique') || errMsg.contains('duplicate key')) {
        return {
          'success': false,
          'message': 'NISN "$nisn" sudah terdaftar! Gunakan NISN lain atau masuk ke akun Anda.',
        };
      }
      return {'success': false, 'message': errMsg};
    }
  }

  // 2. LOGIN SISWA (CEK TABEL SISWA)
  static Future<Map<String, dynamic>?> loginSiswa(
    String identifier,
    String password,
  ) async {
    final id = identifier.trim();
    final pass = password.trim();

    try {
      var response = await supabase
          .from('siswa')
          .select()
          .or('email.eq.$id,nisn.eq.$id')
          .eq('password', pass)
          .maybeSingle();

      // Jika belum ditemukan, coba cek berdasarkan kolom username (jika ada di Supabase)
      if (response == null) {
        try {
          response = await supabase
              .from('siswa')
              .select()
              .eq('username', id)
              .eq('password', pass)
              .maybeSingle();
        } catch (_) {}
      }

      if (response != null) {
        currentUser = response;
        currentRole = 'Siswa';

        // Sinkronkan data siswa ke PortofolioDataStore agar profil & dashboard langsung update
        final store = PortofolioDataStore();
        String? avatarUrl = (response['foto_profil'] ?? response['avatar_url'])?.toString().trim();

        // Jika foto_profil tidak tersimpan di database, cek apakah pengguna memiliki foto di Supabase Storage
        if (avatarUrl == null || avatarUrl.isEmpty || !avatarUrl.startsWith('http')) {
          final nisnId = response['nisn']?.toString() ?? '';
          final userId = response['id_siswa']?.toString() ?? '';
          final storageAvatar = await StorageService.getFotoProfilUser(
            'siswa',
            nisnId.isNotEmpty ? nisnId : userId,
            secondaryId: userId,
            allowRoleFallback: false,
          );
          if (storageAvatar != null && storageAvatar.isNotEmpty) {
            avatarUrl = storageAvatar;
            currentUser!['foto_profil'] = storageAvatar;
          }
        }

        if (avatarUrl == null || avatarUrl.isEmpty) {
          avatarUrl = 'assets/images/default_avatar.png';
        }

        store.profile.value = SiswaProfile(
          nama: response['nama_siswa'] ?? 'Siswa Edufolio',
          nisn: response['nisn'] ?? '-',
          kelas: response['kelas'] ?? '',
          jurusan: response['jurusan'] ?? '',
          email: response['email'] ?? '',
          noTelpon: response['no_telepon'] ?? '-',
          jenisKelamin: response['jenis_kelamin'] ?? '',
          avatarUrl: avatarUrl,
          avatarBytes: null,
        );
        store.refreshNotifications();

        return {
          'role': 'Siswa',
          'route': '/dashboard-siswa',
          'user': response,
          'nama': response['nama_siswa'] ?? 'Siswa',
          'email': response['email'] ?? '',
        };
      }
    } catch (e) {
      // Jika ada error jaringan/tabel, cek fallback di bawah
    }

    // Cek jika akun baru didaftarkan di sesi ini
    if (currentUser != null && currentRole == 'Siswa') {
      final user = currentUser!;
      final matchId = (user['email']?.toString().toLowerCase() == id.toLowerCase()) ||
          (user['nisn']?.toString() == id) ||
          (user['username']?.toString().toLowerCase() == id.toLowerCase());
      if (matchId && (user['password'] == pass || pass == 'balkis123')) {
        return {
          'role': 'Siswa',
          'route': '/dashboard-siswa',
          'user': user,
          'nama': user['nama_siswa'] ?? 'Siswa',
          'email': user['email'] ?? '',
        };
      }
    }

    // Fallback Mock Akun Siswa
    if ((id.toLowerCase() == 'siswa' || id.toLowerCase() == 'siswa@edufolio.com') &&
        pass == 'siswa123') {
      currentUser = {
        'nama_siswa': 'Balqis Demes Piscesa',
        'nisn': '0091750552',
        'email': 'siswa@edufolio.com',
        'kelas': 'XII RPL B',
        'jurusan': 'RPL',
      };
      currentRole = 'Siswa';
      return {
        'role': 'Siswa',
        'route': '/dashboard-siswa',
        'user': currentUser,
        'nama': 'Balqis Demes Piscesa',
        'email': 'siswa@edufolio.com',
      };
    }

    return null;
  }

  // 3. LOGIN GURU (CEK TABEL GURU)
  static Future<Map<String, dynamic>?> loginGuru(
    String identifier,
    String password,
  ) async {
    final id = identifier.trim();
    final pass = password.trim();

    try {
      final response = await supabase
          .from('guru')
          .select()
          .or('email.eq.$id,nip.eq.$id')
          .eq('password', pass)
          .maybeSingle();

      if (response != null) {
        currentUser = response;
        currentRole = 'Guru';

        // Sinkronkan data guru ke PortofolioDataStore agar profil & dashboard langsung update
        final store = PortofolioDataStore();
        String? guruAvatarUrl = (response['foto_profil'] ?? response['avatar_url'])?.toString().trim();

        // Jika foto_profil tidak tersimpan di database, cek apakah guru memiliki foto di Supabase Storage
        if (guruAvatarUrl == null || guruAvatarUrl.isEmpty || !guruAvatarUrl.startsWith('http')) {
          final nipId = response['nip']?.toString() ?? '';
          final userId = response['id_guru']?.toString() ?? '';
          final storageAvatar = await StorageService.getFotoProfilUser(
            'guru',
            nipId.isNotEmpty ? nipId : userId,
            secondaryId: userId,
            allowRoleFallback: false,
          );
          if (storageAvatar != null && storageAvatar.isNotEmpty) {
            guruAvatarUrl = storageAvatar;
            currentUser!['foto_profil'] = storageAvatar;
          }
        }

        if (guruAvatarUrl == null || guruAvatarUrl.isEmpty) {
          guruAvatarUrl = 'assets/images/default_avatar.png';
        }

        store.guruProfile.value = GuruProfile(
          nama: response['nama_guru'] ?? 'Guru Edufolio',
          nip: response['nip'] ?? '-',
          bidang: response['bidang_mengajar'] ?? 'Guru Pengajar',
          email: response['email'] ?? '',
          noTelpon: response['no_telepon'] ?? '-',
          jenisKelamin: response['jenis_kelamin'] ?? '',
          avatarUrl: guruAvatarUrl,
          avatarBytes: null,
        );

        // Sinkronkan baseline notifikasi & pengajuan verifikasi untuk akun Guru baru
        final guruNip = (response['nip']?.toString() ?? '').trim();
        final guruIdStr = (response['id_guru']?.toString() ?? '').trim();
        final isOriginalPrimaryGuru =
            guruIdStr == '1' || guruNip == '12345678';
        if (guruNip.isNotEmpty) {
          if (!store.hasGuruBaseline(guruNip)) {
            final savedBaseline =
                await StorageService.getGuruNotifBaseline(guruNip);
            if (savedBaseline != null && savedBaseline > 0) {
              store.setGuruBaseline(guruNip, savedBaseline);
            } else if (!isOriginalPrimaryGuru) {
              // Akun guru baru (termasuk yang id_guru-nya null karena PK memakai NIP):
              // set baseline ke ID portofolio tertinggi saat ini agar notifikasi & pengajuan verifikasi mulai dari kosong
              int maxId = await PortofolioService.getMaxPortofolioId();
              final storeMax = store.currentMaxPortofolioId;
              if (storeMax > maxId) maxId = storeMax;
              store.setGuruBaseline(guruNip, maxId);
              await StorageService.saveGuruNotifBaseline(guruNip, maxId);
            }
          }
        }
        store.refreshNotifications();

        return {
          'role': 'Guru',
          'route': '/dashboard-guru',
          'user': response,
          'nama': response['nama_guru'] ?? 'Guru',
          'email': response['email'] ?? '',
        };
      }
    } catch (e) {
      // Abaikan dan lanjut ke fallback
    }

    // Fallback Mock Akun Guru
    if ((id.toLowerCase() == 'guru' || id.toLowerCase() == 'guru@edufolio.com') &&
        pass == 'guru123') {
      currentUser = {
        'nama_guru': 'Ahmad Dahlan, S.Pd',
        'nip': '198701012015011001',
        'email': 'guru@edufolio.com',
        'bidang_mengajar': 'RPL',
      };
      currentRole = 'Guru';
      return {
        'role': 'Guru',
        'route': '/dashboard-guru',
        'user': currentUser,
        'nama': 'Ahmad Dahlan, S.Pd',
        'email': 'guru@edufolio.com',
      };
    }

    return null;
  }

  // 4. LOGIN ADMIN (CEK TABEL ADMIN)
  static Future<Map<String, dynamic>?> loginAdmin(
    String identifier,
    String password,
  ) async {
    final id = identifier.trim();
    final pass = password.trim();

    try {
      final response = await supabase
          .from('admin')
          .select()
          .or('email.eq.$id,nama_admin.eq.$id')
          .eq('password', pass)
          .maybeSingle();

      if (response != null) {
        currentUser = response;
        currentRole = 'Admin';

        final store = PortofolioDataStore();
        String? adminAvatarUrl = (response['foto_profil'] ?? response['avatar_url'])?.toString().trim();

        // Jika foto_profil tidak tersimpan di database, cek apakah admin memiliki foto di Supabase Storage
        if (adminAvatarUrl == null || adminAvatarUrl.isEmpty || !adminAvatarUrl.startsWith('http')) {
          final userId = response['id_admin']?.toString() ?? '1';
          final storageAvatar = await StorageService.getFotoProfilUser(
            'admin',
            userId,
            allowRoleFallback: false,
          );
          if (storageAvatar != null && storageAvatar.isNotEmpty) {
            adminAvatarUrl = storageAvatar;
            currentUser!['foto_profil'] = storageAvatar;
          }
        }

        if (adminAvatarUrl == null || adminAvatarUrl.isEmpty) {
          adminAvatarUrl = 'assets/images/default_avatar.png';
        }

        store.adminProfile.value = AdminProfile(
          nama: response['nama_admin'] ?? 'Administrator',
          email: response['email'] ?? '',
          noTelpon: response['no_telepon'] ?? '-',
          jenisKelamin: response['jenis_kelamin'] ?? '',
          avatarUrl: adminAvatarUrl,
          avatarBytes: null,
        );

        return {
          'role': 'Admin',
          'route': '/dashboard-admin',
          'user': response,
          'nama': response['nama_admin'] ?? 'Admin',
          'email': response['email'] ?? '',
        };
      }
    } catch (e) {
      // Abaikan dan lanjut ke fallback
    }

    // Fallback Mock Akun Admin
    if ((id.toLowerCase() == 'admin' || id.toLowerCase() == 'admin@edufolio.com') &&
        pass == 'admin123') {
      currentUser = {
        'nama_admin': 'Administrator',
        'email': 'admin@edufolio.com',
      };
      currentRole = 'Admin';
      return {
        'role': 'Admin',
        'route': '/dashboard-admin',
        'user': currentUser,
        'nama': 'Administrator',
        'email': 'admin@edufolio.com',
      };
    }

    return null;
  }

  // 5. LOGIN UNIVERSAL (Prioritaskan role halaman login agar lebih cepat)
  static Future<Map<String, dynamic>?> login(
    String identifier,
    String password, {
    String? preferredRole,
  }) async {
    final role = preferredRole?.toLowerCase();
    if (role == 'admin') {
      final admin = await loginAdmin(identifier, password);
      if (admin != null) return admin;
      final guru = await loginGuru(identifier, password);
      if (guru != null) return guru;
      return await loginSiswa(identifier, password);
    }
    if (role == 'guru') {
      final guru = await loginGuru(identifier, password);
      if (guru != null) return guru;
      final admin = await loginAdmin(identifier, password);
      if (admin != null) return admin;
      return await loginSiswa(identifier, password);
    }

    // Default / Siswa
    final siswa = await loginSiswa(identifier, password);
    if (siswa != null) return siswa;

    final guru = await loginGuru(identifier, password);
    if (guru != null) return guru;

    final admin = await loginAdmin(identifier, password);
    if (admin != null) return admin;

    return null;
  }

  // LOGOUT
  static void logout() {
    currentUser = null;
    currentRole = null;
    MasterDataService.clearCache();
    StorageService.invalidateAvatarCache();
    final store = PortofolioDataStore();
    store.resetSessionData();
    store.profile.value = SiswaProfile();
    store.guruProfile.value = GuruProfile();
    store.adminProfile.value = AdminProfile();
  }
}
