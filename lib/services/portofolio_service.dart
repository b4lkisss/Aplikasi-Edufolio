import 'package:supabase_flutter/supabase_flutter.dart';
import '../screens/siswa/portofolio_data.dart';
import 'auth_service.dart';
import 'storage_service.dart';

class PortofolioService {
  static SupabaseClient get supabase => Supabase.instance.client;

  // 1. DAPATKAN ATAU BUAT KATEGORI
  static Future<dynamic> getOrCreateKategoriId(String namaKategori) async {
    try {
      final existing = await supabase
          .from('kategori')
          .select('id_kategori')
          .ilike('nama_kategori', namaKategori.trim())
          .maybeSingle();

      if (existing != null) {
        return existing['id_kategori'];
      }

      // Jika belum ada, buat kategori baru
      final baru = await supabase.from('kategori').insert({
        'nama_kategori': namaKategori.trim(),
      }).select('id_kategori').single();

      return baru['id_kategori'];
    } catch (e) {
      return 1; // Fallback default id 1
    }
  }

  // 2. DAPATKAN IDENTITAS SISWA AKTIF (NISN SEBAGAI UTAMA, ID_SISWA SEBAGAI LEGACY)
  static Future<Map<String, dynamic>> getActiveSiswaIdentity() async {
    String? nisn;
    dynamic idSiswa;

    if (AuthService.currentUser != null) {
      nisn = AuthService.currentUser!['nisn']?.toString();
      idSiswa = AuthService.currentUser!['id_siswa'];
    }

    if (nisn != null && nisn.isNotEmpty) {
      return {'nisn': nisn, 'id_siswa': idSiswa};
    }

    try {
      final firstSiswa = await supabase
          .from('siswa')
          .select('nisn, id_siswa')
          .limit(1)
          .maybeSingle();

      if (firstSiswa != null) {
        return {
          'nisn': firstSiswa['nisn']?.toString(),
          'id_siswa': firstSiswa['id_siswa'],
        };
      }
    } catch (_) {}

    return {'nisn': nisn ?? '', 'id_siswa': idSiswa};
  }

  static Future<dynamic> getActiveSiswaId() async {
    final identity = await getActiveSiswaIdentity();
    return identity['id_siswa'] ?? 1;
  }

  // 3. TAMBAH PORTOFOLIO KE SUPABASE (Tabel portofolio_siswa & verifikasi)
  static Future<Map<String, dynamic>> tambahPortofolio({
    required String judul,
    required String kategori,
    required String deskripsi,
    required String link,
    String? fileUrl,
    String? tingkat,
    String? peran,
    List<String>? skills,
    String? tanggal,
  }) async {
    try {
      final identity = await getActiveSiswaIdentity();
      final String? activeNisn = identity['nisn'];
      final dynamic legacyIdSiswa = identity['id_siswa'];
      final idKategori = await getOrCreateKategoriId(kategori);

      String tglFormatted = tanggal ??
          DateTime.now().toIso8601String().substring(0, 10);
      if (tglFormatted.contains('/')) {
        final parts = tglFormatted.split('/');
        if (parts.length == 3) {
          tglFormatted = '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}';
        }
      }

      // Coba simpan dengan format tanggal (YYYY-MM-DD) yang aman untuk kolom ber-tipe date di Postgres
      final basePayload = <String, dynamic>{
        if (activeNisn != null && activeNisn.isNotEmpty) 'nisn': activeNisn,
        if (legacyIdSiswa != null) 'id_siswa': legacyIdSiswa,
        'id_kategori': idKategori,
        'judul_portofolio': judul,
        'deskripsi': deskripsi,
        'tanggal_portofolio': tglFormatted.length > 10 ? tglFormatted.substring(0, 10) : tglFormatted,
        'link_pendukung': link,
        'file_pendukung': fileUrl ?? link,
      };

      final cleanPeran = (peran ?? '').trim();
      final cleanSkills = (skills != null && skills.isNotEmpty)
          ? skills.map((s) => s.trim()).where((s) => s.isNotEmpty).join(', ')
          : '';

      // A. Insert ke tabel portofolio_siswa (mendukung kolom peran & skills/skill)
      Map<String, dynamic> portoResponse;
      try {
        portoResponse = await supabase.from('portofolio_siswa').insert({
          ...basePayload,
          'peran': cleanPeran,
          'skills': cleanSkills,
        }).select().single();
      } catch (_) {
        try {
          portoResponse = await supabase.from('portofolio_siswa').insert({
            ...basePayload,
            'peran': cleanPeran,
            'skill': cleanSkills,
          }).select().single();
        } catch (_) {
          portoResponse = await supabase
              .from('portofolio_siswa')
              .insert(basePayload)
              .select()
              .single();
        }
      }

      final idPortofolio = portoResponse['id_portofolio'];

      // B. Otomatis buat entri verifikasi dengan status 'Menunggu'
      try {
        await supabase.from('verifikasi').insert({
          'id_portofolio': idPortofolio,
          'status_verifikasi': 'Menunggu',
          'tanggal_verifikasi': tglFormatted,
        });
      } catch (e) {
        // Jika tabel verifikasi butuh kolom tertentu atau id_guru opsional
      }

      return {'success': true, 'data': portoResponse};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Helper: Format tanggal dan jam ramah tampilan
  static String formatTanggalDanJam(dynamic rawDate, dynamic rawTimestamp) {
    String datePart = '';
    String timePart = '';

    // 1. Prioritaskan rawDate (tanggal_portofolio / tanggal_verifikasi) untuk bagian tanggal
    if (rawDate != null && rawDate.toString().trim().isNotEmpty) {
      final str = rawDate.toString().trim();
      if (str.contains('T') || (str.contains(' ') && str.contains(':'))) {
        try {
          final dt = DateTime.parse(str.replaceAll(' ', 'T')).toLocal();
          datePart =
              '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
          timePart =
              '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
        } catch (_) {}
      }
      if (datePart.isEmpty) {
        if (str.contains('/')) {
          final parts = str.split(' ').first.split('/');
          if (parts.length == 3) {
            datePart =
                '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}';
          }
        } else {
          datePart = str.split(' ').first;
        }
      }
    }

    // 2. Ambil jam dari rawTimestamp (misal created_at), dan pakai tanggalnya hanya jika datePart masih kosong
    if (rawTimestamp != null && rawTimestamp.toString().trim().isNotEmpty) {
      try {
        final dt = DateTime.parse(rawTimestamp.toString()).toLocal();
        if (datePart.isEmpty) {
          datePart =
              '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
        }
        if (timePart.isEmpty) {
          timePart =
              '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
        }
      } catch (_) {}
    }

    if (datePart.isEmpty) {
      final now = DateTime.now();
      datePart =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    }

    if (timePart.isNotEmpty) {
      return '$datePart $timePart';
    }
    return datePart;
  }

  // 4. AMBIL SEMUA PORTOFOLIO DARI SUPABASE
  static Future<List<PortofolioItem>> fetchAllPortofolio() async {
    try {
      dynamic res;
      try {
        // Query dengan foreign key baru nisn
        res = await supabase.from('portofolio_siswa').select('''
          *,
          siswa (nisn, id_siswa, nama_siswa, kelas),
          kategori:id_kategori (id_kategori, nama_kategori),
          verifikasi (id_verifikasi, status_verifikasi, catatan, nip, id_guru, tanggal_verifikasi, created_at),
          penilaian (id_penilaian, nilai, catatan, nip, id_guru, tanggal_penilaian, created_at)
        ''').order('id_portofolio', ascending: false);
      } catch (_) {
        // Fallback jika constraint eksplisit dibutuhkan
        try {
          res = await supabase.from('portofolio_siswa').select('''
            *,
            siswa:fk_portofolio_siswa_nisn (nisn, id_siswa, nama_siswa, kelas),
            kategori:id_kategori (id_kategori, nama_kategori),
            verifikasi (id_verifikasi, status_verifikasi, catatan, nip, id_guru, tanggal_verifikasi, created_at),
            penilaian (id_penilaian, nilai, catatan, nip, id_guru, tanggal_penilaian, created_at)
          ''').order('id_portofolio', ascending: false);
        } catch (_) {
          // Fallback ke relasi id_siswa lama jika belum dimigrasi penuh
          res = await supabase.from('portofolio_siswa').select('''
            *,
            siswa:id_siswa (id_siswa, nama_siswa, kelas, nisn),
            kategori:id_kategori (id_kategori, nama_kategori),
            verifikasi (id_verifikasi, status_verifikasi, catatan, tanggal_verifikasi, created_at),
            penilaian (id_penilaian, nilai, catatan)
          ''').order('id_portofolio', ascending: false);
        }
      }

      final avatarMap = await StorageService.getAllAvatarUrlsMap();
      final List<PortofolioItem> items = [];

      for (var row in (res as List)) {
        final id = row['id_portofolio'].toString();
        final judul = row['judul_portofolio'] ?? 'Karya Siswa';
        final deskripsi = row['deskripsi'] ?? '';
        final rawTglPorto = row['tanggal_portofolio'];
        final rawCreatedAt = row['created_at'];
        final formattedUpload = formatTanggalDanJam(rawTglPorto, rawCreatedAt);
        final tgl = rawTglPorto?.toString() ?? '2025';
        final link = row['link_pendukung'] ?? '';

        // Kategori
        String namaKategori = 'Projek';
        if (row['kategori'] != null && row['kategori']['nama_kategori'] != null) {
          namaKategori = row['kategori']['nama_kategori'];
        }

        // Siswa
        String namaSiswa = 'Siswa Edufolio';
        String kelas = 'XII RPL B';
        String? idSiswaStr;
        String? nisnStr;
        if (row['siswa'] != null) {
          namaSiswa = row['siswa']['nama_siswa'] ?? namaSiswa;
          kelas = row['siswa']['kelas'] ?? kelas;
          idSiswaStr = row['siswa']['id_siswa']?.toString();
          nisnStr = row['siswa']['nisn']?.toString();
        } else {
          if (row['nisn'] != null) {
            nisnStr = row['nisn'].toString();
          }
          if (row['id_siswa'] != null) {
            idSiswaStr = row['id_siswa'].toString();
          }
        }

        final String siswaAvatar =
            (idSiswaStr != null ? avatarMap['siswa_$idSiswaStr'] : null) ??
            (nisnStr != null ? avatarMap['siswa_$nisnStr'] : null) ??
            PortofolioItem.defaultAvatar;

        // Status Verifikasi
        String status = 'Menunggu';
        String? catatanVerifikasi;
        String? tglVerifFormatted;
        if (row['verifikasi'] != null && (row['verifikasi'] as List).isNotEmpty) {
          final verif = (row['verifikasi'] as List).first;
          status = verif['status_verifikasi'] ?? 'Menunggu';
          catatanVerifikasi = verif['catatan'];
          tglVerifFormatted = formatTanggalDanJam(
            verif['tanggal_verifikasi'],
            verif['created_at'],
          );
        }

        // Penilaian (skala 0 - 5)
        int? rating;
        String? catatanNilai;
        if (row['penilaian'] != null && (row['penilaian'] as List).isNotEmpty) {
          final penList = row['penilaian'] as List;
          final pen = penList.last;
          rating = PortofolioItem.normalizeRating(pen['nilai']);
          catatanNilai = pen['catatan']?.toString();
        }

        final filePendukung = row['file_pendukung']?.toString() ?? '';
        String img = (filePendukung.isNotEmpty && filePendukung.startsWith('http'))
            ? filePendukung
            : (link.isNotEmpty && (link.startsWith('http://') || link.startsWith('https://'))
                ? link
                : 'https://images.unsplash.com/photo-1589829545856-d10d557cf95f?auto=format&fit=crop&w=600&q=80');

        // Peran & Skills dari Supabase (mendukung kolom 'skills' maupun 'skill', baik teks koma maupun list)
        final String peranDb = (row['peran'] ?? '').toString().trim();
        final dynamic rawSkills = row['skills'] ?? row['skill'];
        List<String> skillsDb = [];
        if (rawSkills is List) {
          skillsDb = rawSkills
              .map((s) => s.toString().trim())
              .where((s) => s.isNotEmpty)
              .toList();
        } else if (rawSkills != null && rawSkills.toString().trim().isNotEmpty) {
          skillsDb = rawSkills
              .toString()
              .replaceAll('[', '')
              .replaceAll(']', '')
              .replaceAll('"', '')
              .split(',')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList();
        }

        final String tingkatDb = (row['tingkat'] ?? 'Provinsi').toString().trim();

        items.add(PortofolioItem(
          id: id,
          judul: judul,
          kategori: namaKategori,
          tingkat: tingkatDb.isNotEmpty ? tingkatDb : 'Provinsi',
          deskripsi: deskripsi,
          tanggal: tgl,
          peran: peranDb,
          skills: skillsDb,
          link: link,
          status: status,
          namaSiswa: namaSiswa,
          kelas: kelas,
          nisn: (nisnStr != null && nisnStr.isNotEmpty) ? nisnStr : '-',
          avatarUrl: siswaAvatar,
          catatan: (catatanNilai != null && catatanNilai.trim().isNotEmpty)
              ? catatanNilai
              : catatanVerifikasi,
          rating: rating,
          imageUrl: img,
          tanggalUnggah: formattedUpload,
          tanggalVerifikasi: tglVerifFormatted,
          idSiswa: idSiswaStr,
        ));
      }

      return items;
    } catch (e) {
      return [];
    }
  }

  // 5. UPDATE STATUS VERIFIKASI (ROLE GURU)
  static Future<bool> updateStatusVerifikasi({
    required dynamic idPortofolio,
    required String newStatus, // 'Disetujui' atau 'Ditolak'
    String? catatan,
    String? tanggalVerifikasi,
  }) async {
    try {
      final now = DateTime.now();
      final nowTimeStr =
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      final nowDateStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final tglShort = nowDateStr;
      final tglWithTime = tanggalVerifikasi ?? '$nowDateStr $nowTimeStr';

      final activeNip = AuthService.currentUser != null
          ? AuthService.currentUser!['nip']?.toString()
          : null;
      final legacyIdGuru = AuthService.currentUser != null
          ? AuthService.currentUser!['id_guru']
          : null;

      // Coba simpan tanggal + jam terlebih dahulu, jika tipe kolom di Supabase adalah date murni, fallback ke YYYY-MM-DD
      bool updateSuccess = false;
      for (final tglCandidate in [tglWithTime, tglShort]) {
        final payload = <String, dynamic>{
          'status_verifikasi': newStatus,
          'catatan': catatan,
          'tanggal_verifikasi': tglCandidate,
          if (activeNip != null && activeNip.isNotEmpty) 'nip': activeNip,
          if (legacyIdGuru != null) 'id_guru': legacyIdGuru,
        };

        try {
          final existing = await supabase
              .from('verifikasi')
              .select('id_verifikasi')
              .eq('id_portofolio', idPortofolio)
              .maybeSingle();

          if (existing != null) {
            await supabase
                .from('verifikasi')
                .update(payload)
                .eq('id_portofolio', idPortofolio);
          } else {
            await supabase.from('verifikasi').insert({
              'id_portofolio': idPortofolio,
              ...payload,
            });
          }
          updateSuccess = true;
          break;
        } catch (_) {
          // Lanjutkan ke format berikutnya jika terjadi type mismatch
        }
      }

      return updateSuccess;
    } catch (e) {
      return false;
    }
  }

  // 6. SIMPAN PENILAIAN (ROLE GURU - SKALA 0 SAMPAI 5)
  static Future<bool> simpanPenilaian({
    required dynamic idPortofolio,
    required int nilai, // 0 - 5
    String? catatan,
  }) async {
    try {
      final tgl = DateTime.now().toIso8601String().substring(0, 10);
      final portId = int.tryParse(idPortofolio.toString()) ?? idPortofolio;
      final safeNilai = nilai.clamp(0, 5);

      String? activeNip = AuthService.currentUser != null
          ? AuthService.currentUser!['nip']?.toString()
          : null;
      dynamic legacyIdGuru = AuthService.currentUser != null
          ? AuthService.currentUser!['id_guru']
          : null;

      if (activeNip == null && legacyIdGuru == null) {
        try {
          final firstGuru = await supabase
              .from('guru')
              .select('nip, id_guru')
              .limit(1)
              .maybeSingle();
          if (firstGuru != null) {
            activeNip = firstGuru['nip']?.toString();
            legacyIdGuru = firstGuru['id_guru'];
          }
        } catch (_) {}
      }

      final payload = <String, dynamic>{
        'nilai': safeNilai,
        'catatan': catatan ?? '',
        'tanggal_penilaian': tgl,
        if (activeNip != null && activeNip.isNotEmpty) 'nip': activeNip,
        if (legacyIdGuru != null) 'id_guru': legacyIdGuru,
      };

      final existing = await supabase
          .from('penilaian')
          .select('id_penilaian')
          .eq('id_portofolio', portId)
          .maybeSingle();

      if (existing != null) {
        await supabase.from('penilaian').update(payload).eq('id_portofolio', portId);
      } else {
        await supabase.from('penilaian').insert({
          'id_portofolio': portId,
          ...payload,
        });
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  // 7. AMBIL ID PORTOFOLIO TERTINGGI SAAT INI (UNTUK BASELINE NOTIFIKASI GURU BARU)
  static Future<int> getMaxPortofolioId() async {
    try {
      final row = await supabase
          .from('portofolio_siswa')
          .select('id_portofolio')
          .order('id_portofolio', ascending: false)
          .limit(1)
          .maybeSingle();
      if (row != null && row['id_portofolio'] != null) {
        return int.tryParse(row['id_portofolio'].toString()) ?? 0;
      }
    } catch (_) {}
    return 0;
  }
}
