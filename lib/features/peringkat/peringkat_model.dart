// =====================================================================
// FILE 1: peringkat_model.dart
// FUNGSI : bentuk data peringkat + pilihan Jenis (Desa/Kecamatan)
//          + pilihan Periode (Bulan Ini, dst).
// =====================================================================

// =====================================================================
// KELOMPOK 1A: KELAS PeringkatItem (wadah SATU baris peringkat)
// =====================================================================
class PeringkatItem {
  final int rank; // nomor peringkat (1, 2, 3, ...)
  final String nama; // nama desa / kecamatan
  final num poin; // jumlah poin; num = bisa bulat atau desimal
  final String? foto; // URL foto; tanda ? = boleh null (kosong)
  final String? kecamatan; // opsional, dipakai untuk teks "Kec. ..."
  // final = nilainya tidak bisa diubah setelah objek dibuat

  // Konstruktor: cara membuat objek PeringkatItem
  PeringkatItem({
    required this.rank, // required = WAJIB diisi
    required this.nama, // wajib
    required this.poin, // wajib
    this.foto, // boleh tidak diisi
    this.kecamatan, // boleh tidak diisi
  });

  // ===================================================================
  // KELOMPOK 1B: fromJson (mengubah JSON dari backend jadi objek Dart)
  // ===================================================================
  // factory = konstruktor yang membuat objek dari data lain (Map JSON)
  factory PeringkatItem.fromJson(Map<String, dynamic> j) {
    // Coba 3 kemungkinan nama kunci; ?? = "kalau kiri null, pakai kanan"
    final kec = j['kecamatan'] ?? j['nama_kecamatan'] ?? j['sub'];
    return PeringkatItem(
      // '${...}' mengubah nilai apa pun jadi teks, tryParse ubah ke angka.
      // Kalau gagal -> null, lalu ?? 0 mengisi 0 (aplikasi tidak crash)
      rank: int.tryParse('${j['rank']}') ?? 0,
      // Kalau nama kosong, diganti '-'
      nama: '${j['nama'] ?? '-'}',
      // Sama seperti rank, tapi num (bisa desimal)
      poin: num.tryParse('${j['poin']}') ?? 0,
      // Foto null atau string kosong -> dijadikan null
      foto: (j['foto'] == null || '${j['foto']}'.isEmpty) ? null : '${j['foto']}',
      // Kecamatan null atau kosong -> null
      kecamatan: (kec == null || '$kec'.isEmpty) ? null : '$kec',
    );
  }
}

// =====================================================================
// KELOMPOK 1C: ENUM PILIHAN
// =====================================================================

// Jenis peringkat: hanya 2 pilihan (dipakai tombol Desa/Kecamatan)
enum PeringkatJenis { desa, kecamatan }

// Periode peringkat. Tiap pilihan membawa 2 teks: (kode, label)
enum PeringkatPeriode {
  bulanIni('bulan_ini', 'Bulan Ini'),
  bulanLalu('bulan_lalu', 'Bulan Lalu'),
  tahunIni('tahun_ini', 'Tahun Ini'),
  tahunLalu('tahun_lalu', 'Tahun Lalu'); // titik koma menutup daftar nilai enum

  final String kode; // dikirim ke backend: ?periode=bulan_ini
  final String label; // ditampilkan di layar: "Bulan Ini"
  const PeringkatPeriode(this.kode, this.label); // konstruktor enum

  // ===================================================================
  // KELOMPOK 1D: TEKS RENTANG TANGGAL (hanya tampilan di mobile)
  // ===================================================================

  // Daftar nama bulan; awalan _ = privat (hanya dipakai di file ini)
  static const _bulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  /// Contoh: "1 - 30 November 2026" atau "1 Januari - 31 Desember 2026"
  // get = getter, dipanggil tanpa kurung: periode.rentang
  String get rentang {
    final now = DateTime.now(); // waktu sekarang
    switch (this) {
      // this = periode yang sedang dipilih
      case PeringkatPeriode.bulanIni:
        return _rentangBulan(DateTime(now.year, now.month, 1));
      case PeringkatPeriode.bulanLalu:
        // month - 1; kalau Januari, DateTime otomatis mundur ke Desember
        return _rentangBulan(DateTime(now.year, now.month - 1, 1));
      case PeringkatPeriode.tahunIni:
        return '1 Januari - 31 Desember ${now.year}';
      case PeringkatPeriode.tahunLalu:
        return '1 Januari - 31 Desember ${now.year - 1}';
    }
  }

  // Membuat teks "1 - <tanggal akhir> <Bulan> <Tahun>"
  static String _rentangBulan(DateTime awal) {
    // Trik: hari ke-0 bulan depan = hari terakhir bulan ini (28/30/31 otomatis)
    final akhir = DateTime(awal.year, awal.month + 1, 0);
    // _bulan[month - 1] karena indeks daftar mulai dari 0
    return '1 - ${akhir.day} ${_bulan[awal.month - 1]} ${awal.year}';
  }
}
