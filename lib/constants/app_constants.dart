// Konstanta Kelas dan Jurusan untuk Aplikasi Edufolio

class AppConstants {
  // Jurusan hanya: RPL, Metro, Elin, TKJ
  static const List<String> daftarJurusan = [
    'RPL',
    'Metro',
    'Elin',
    'TKJ',
  ];

  // Kelas: X, XI, XII
  // RPL: A - D
  // TKJ: A - D
  // Elin: A - B
  // Metro: A - B
  static const List<String> daftarKelas = [
    // KELAS X
    'X RPL A',
    'X RPL B',
    'X RPL C',
    'X RPL D',
    'X TKJ A',
    'X TKJ B',
    'X TKJ C',
    'X TKJ D',
    'X Elin A',
    'X Elin B',
    'X Metro A',
    'X Metro B',

    // KELAS XI
    'XI RPL A',
    'XI RPL B',
    'XI RPL C',
    'XI RPL D',
    'XI TKJ A',
    'XI TKJ B',
    'XI TKJ C',
    'XI TKJ D',
    'XI Elin A',
    'XI Elin B',
    'XI Metro A',
    'XI Metro B',

    // KELAS XII
    'XII RPL A',
    'XII RPL B',
    'XII RPL C',
    'XII RPL D',
    'XII TKJ A',
    'XII TKJ B',
    'XII TKJ C',
    'XII TKJ D',
    'XII Elin A',
    'XII Elin B',
    'XII Metro A',
    'XII Metro B',
  ];

  // Filter Periode Waktu dalam Bahasa Indonesia
  static const List<String> periodOptions = [
    'Semua',
    'Hari Ini',
    'Kemarin',
    'Minggu Ini',
    'Minggu Lalu',
    'Bulan Ini',
    'Bulan Lalu',
    'Tahun Ini',
    'Tahun Lalu',
  ];
}
