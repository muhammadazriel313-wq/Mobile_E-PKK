// =====================================================================
// FILE 3: peringkat_widgets.dart
// FUNGSI : komponen tampilan (warna, toggle, kartu periode, baris
//          peringkat, kartu podium, bottom sheet pilih periode).
// SATUAN : screenutil -> .w lebar, .h tinggi, .sp huruf, .r radius/ukuran
// =====================================================================

// =====================================================================
// KELOMPOK 3A: IMPORT DAN KELAS WARNA
// =====================================================================
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart'; // .w .h .sp .r
import 'peringkat_model.dart';

// Semua warna dikumpulkan di satu tempat; ubah tema cukup di sini.
// Color(0xFF0B6EC7): FF = tidak transparan, 0B6EC7 = kode RGB.
class PeringkatColors {
  static const biru = Color(0xFF0B6EC7); // warna Figma: header & tab aktif
  static const navy = Color(0xFF0B4F8A); // warna teks utama
  static const navyDark = Color(0xFF0A3F73);
  static const headerTop = biru; // atas gradasi header
  static const headerBottom = biru; // bawah gradasi (sama -> jadi polos)
  static const pill = Color(0xFFE6F0FA); // latar kapsul toggle
  static const softBlue = Color(0xFFE8F1FB); // biru muda
  static const border = Color(0xFFDCE6F1); // garis tepi
  static const grey = Color(0xFF6B7280); // teks kecil abu-abu

  // Warna juara 1 (emas)
  static const gold = Color(0xFFF5B82E);
  static const goldBg = Color(0xFFFFF1CC);
  static const goldBorder = Color(0xFFFBD777);
  // Warna juara 2 (perak)
  static const silver = Color(0xFF8A94A6);
  static const silverBg = Color(0xFFE9EEF6);
  static const silverBorder = Color(0xFFD3DCE8);
  // Warna juara 3 (perunggu)
  static const bronze = Color(0xFFD9895C);
  static const bronzeBg = Color(0xFFFBE6DB);
  static const bronzeBorder = Color(0xFFF3C9B2);

  // Pilih warna menurut peringkat: 1 emas, 2 perak, selain itu perunggu
  // (a ? b : c = if-else satu baris)
  static Color badge(int rank) =>
      rank == 1 ? gold : rank == 2 ? silver : bronze; // warna lingkaran nomor
  static Color bg(int rank) =>
      rank == 1 ? goldBg : rank == 2 ? silverBg : bronzeBg; // warna latar
  static Color stroke(int rank) =>
      rank == 1 ? goldBorder : rank == 2 ? silverBorder : bronzeBorder; // garis tepi
}

// =====================================================================
// KELOMPOK 3B: DUA FUNGSI BANTU
// =====================================================================

/// 89.2 -> "89,2" | 90 -> "90"
String formatPoin(num poin) {
  // Kalau poin sama dengan pembulatannya (bilangan bulat) -> tanpa desimal
  final s = poin == poin.roundToDouble()
      ? poin.toInt().toString()
      : poin.toStringAsFixed(1); // selain itu 1 desimal
  return s.replaceAll('.', ','); // titik -> koma (format Indonesia)
}

// Teks kecil di bawah nama desa. null berarti tidak ada teks.
String? _subteks(PeringkatItem i) {
  final k = i.kecamatan;
  if (k == null) return null; // tidak ada kecamatan -> tidak ada teks
  // Kalau sudah diawali "kec" pakai apa adanya, kalau belum tambah "Kec. "
  return k.toLowerCase().startsWith('kec') ? k : 'Kec. $k';
}

// =====================================================================
// KELOMPOK 3C: PeringkatToggle (tombol Desa / Kecamatan)
// =====================================================================
// ---------------------------------------------------------------- TOGGLE
// StatelessWidget = tidak menyimpan state sendiri; pilihan aktif datang dari luar
class PeringkatToggle extends StatelessWidget {
  final PeringkatJenis aktif; // jenis yang sedang dipilih
  final ValueChanged<PeringkatJenis> onChanged; // dipanggil saat tombol diketuk
  const PeringkatToggle({super.key, required this.aktif, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    // Fungsi kecil untuk membuat SATU tombol (dipakai 2x supaya tidak mengulang kode)
    Widget tab(String label, PeringkatJenis j) {
      final on = aktif == j; // true kalau tombol ini yang sedang dipilih
      return Expanded(
        // Expanded: dua tombol membagi lebar sama rata
        child: GestureDetector(
          onTap: () => onChanged(j), // kirim pilihan ke luar
          behavior: HitTestBehavior.opaque, // seluruh area tombol bisa diketuk
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200), // animasi halus 200 ms
            height: 40.h,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              // aktif: biru, tidak aktif: transparan
              color: on ? PeringkatColors.biru : Colors.transparent,
              borderRadius: BorderRadius.circular(30.r), // sudut bulat
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                // aktif: teks putih, tidak aktif: teks navy
                color: on ? Colors.white : PeringkatColors.navy,
              ),
            ),
          ),
        ),
      );
    }

    // Kapsul biru muda yang membungkus kedua tombol
    return Container(
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: PeringkatColors.pill,
        borderRadius: BorderRadius.circular(30.r),
      ),
      child: Row(children: [
        tab('Desa', PeringkatJenis.desa),
        tab('Kecamatan', PeringkatJenis.kecamatan),
      ]),
    );
  }
}

// =====================================================================
// KELOMPOK 3D: PeringkatPeriodeCard (kartu periode + ikon kalender)
// =====================================================================
// ---------------------------------------------------------------- KARTU PERIODE
class PeringkatPeriodeCard extends StatelessWidget {
  final PeringkatPeriode periode; // periode yang ditampilkan
  final VoidCallback onTap; // aksi saat ikon kalender diketuk
  const PeringkatPeriodeCard({super.key, required this.periode, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      // Tampilan kartu: latar putih, sudut bulat, garis tepi, bayangan tipis
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: PeringkatColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05), // hitam 5%
            blurRadius: 8, // seberapa kabur
            offset: const Offset(0, 2), // geser 2 piksel ke bawah
          ),
        ],
      ),
      // Row: kiri ke kanan = ikon piala, teks, tombol kalender
      child: Row(children: [
        Icon(Icons.emoji_events_rounded, color: PeringkatColors.gold, size: 34.r),
        SizedBox(width: 12.w), // jarak kosong
        Expanded(
          // teks mengambil sisa lebar
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, // rata kiri
            children: [
              Text('Peringkat ${periode.label}', // contoh: Peringkat Bulan Ini
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis, // kepanjangan -> "..."
                  style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: PeringkatColors.navy)),
              SizedBox(height: 2.h),
              Text('Periode: ${periode.rentang}', // getter dari file 1 (1D)
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.sp, color: PeringkatColors.grey)),
            ],
          ),
        ),
        SizedBox(width: 8.w),
        // InkWell = area yang bisa diketuk, dengan efek riak
        InkWell(
          onTap: onTap, // jalankan aksi dari luar (buka pilihan periode)
          borderRadius: BorderRadius.circular(10.r),
          child: Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: PeringkatColors.softBlue,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(Icons.calendar_month_outlined,
                color: const Color(0xFF2B7BD1), size: 22.r),
          ),
        ),
      ]),
    );
  }
}

// =====================================================================
// KELOMPOK 3E: _Avatar (foto, atau ikon rumah kalau tidak ada)
// =====================================================================
// ---------------------------------------------------------------- BARIS
/// Foto anggota; kalau tidak ada / gagal dimuat -> ikon rumah
// Awalan _ = kelas privat, hanya dipakai di file ini
class _Avatar extends StatelessWidget {
  final PeringkatItem item; // data yang punya foto
  final double ukuran; // diameter lingkaran
  final Color bg; // warna latar lingkaran
  const _Avatar({required this.item, required this.ukuran, required this.bg});

  @override
  Widget build(BuildContext context) {
    // Ikon cadangan, ukurannya 55% dari lingkaran
    final ikon = Icon(Icons.home_rounded,
        color: PeringkatColors.navy, size: ukuran * 0.55);
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle), // bentuk lingkaran
      clipBehavior: Clip.antiAlias, // foto dipotong mengikuti lingkaran
      alignment: Alignment.center,
      child: item.foto == null
          ? ikon // tidak ada foto -> ikon rumah
          : Image.network(
              item.foto!, // ! = pasti tidak null di cabang ini
              width: ukuran,
              height: ukuran,
              fit: BoxFit.cover, // penuhi lingkaran tanpa gepeng
              errorBuilder: (_, __, ___) => ikon, // gagal dimuat -> ikon rumah
            ),
    );
  }
}

// =====================================================================
// KELOMPOK 3F: _Skor DAN _NamaDesa (potongan kecil dipakai ulang)
// =====================================================================

// Menampilkan angka poin di atas tulisan "Poin", rata kanan
class _Skor extends StatelessWidget {
  final num poin;
  const _Skor(this.poin); // parameter posisi (tanpa nama)

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min, // setinggi isinya saja
      crossAxisAlignment: CrossAxisAlignment.end, // rata kanan
      children: [
        Text(formatPoin(poin), // 89.2 -> "89,2"
            style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w800,
                color: PeringkatColors.navy)),
        Text('Poin',
            style: TextStyle(fontSize: 11.sp, color: PeringkatColors.grey)),
      ],
    );
  }
}

// Menampilkan nama desa, dan di bawahnya "Kec. ..." kalau ada
class _NamaDesa extends StatelessWidget {
  final PeringkatItem item;
  const _NamaDesa(this.item);

  @override
  Widget build(BuildContext context) {
    final sub = _subteks(item); // teks "Kec. ..." atau null
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start, // rata kiri
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(item.nama,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: PeringkatColors.navy)),
        // collection-if: teks kecamatan hanya tampil kalau tidak null.
        // Inilah yang membedakan dua desa bernama sama (mis. Babadan).
        if (sub != null)
          Text(sub,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.sp, color: PeringkatColors.grey)),
      ],
    );
  }
}

// =====================================================================
// KELOMPOK 3G: PeringkatTopRow (baris juara 1-3, berwarna)
// =====================================================================
/// Baris juara 1-3 (berwarna)
class PeringkatTopRow extends StatelessWidget {
  final PeringkatItem item;
  const PeringkatTopRow({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    // clamp(1,3) = paksa angka berada di 1..3 supaya fungsi warna aman
    final r = item.rank.clamp(1, 3);
    // Stack = menumpuk widget (baris utama + ikon medali di atasnya)
    return Stack(clipBehavior: Clip.none, children: [
      Container(
        margin: EdgeInsets.symmetric(vertical: 4.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: PeringkatColors.bg(r), // latar emas/perak/perunggu
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: PeringkatColors.stroke(r)),
        ),
        // Susunan kiri ke kanan: nomor, foto, nama, skor
        child: Row(children: [
          Container(
            // lingkaran nomor peringkat
            width: 28.r,
            height: 28.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: PeringkatColors.badge(r), shape: BoxShape.circle),
            child: Text('${item.rank}',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800)),
          ),
          SizedBox(width: 10.w),
          _Avatar(item: item, ukuran: 40.r, bg: Colors.white), // foto
          SizedBox(width: 10.w),
          Expanded(child: _NamaDesa(item)), // nama (mengambil sisa lebar)
          SizedBox(width: 8.w),
          _Skor(item.poin), // poin
        ]),
      ),
      // Medali kecil hanya untuk juara 1, di pojok kanan atas
      if (r == 1)
        Positioned(
          right: 8.w,
          top: 0,
          child: Icon(Icons.workspace_premium_rounded,
              color: PeringkatColors.gold, size: 16.r),
        ),
    ]);
  }
}

// =====================================================================
// KELOMPOK 3H: PeringkatTopBox (kotak pembungkus juara 1-3)
// =====================================================================
/// Kotak berbingkai yang membungkus juara 1-3
class PeringkatTopBox extends StatelessWidget {
  final List<PeringkatItem> items; // daftar juara 1-3
  const PeringkatTopBox({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: PeringkatColors.border),
      ),
      // Tiap data diubah jadi satu baris berwarna, disusun ke bawah
      child: Column(
          children: items.map((e) => PeringkatTopRow(item: e)).toList()),
    );
  }
}

// =====================================================================
// KELOMPOK 3I: PeringkatPlainRow (baris peringkat 4 ke bawah, polos)
// =====================================================================
/// Baris peringkat 4 dst (polos)
class PeringkatPlainRow extends StatelessWidget {
  final PeringkatItem item;
  final bool terakhir; // true kalau baris paling bawah
  const PeringkatPlainRow({super.key, required this.item, this.terakhir = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
      decoration: BoxDecoration(
        // Garis pemisah di bawah baris; baris terakhir tidak diberi garis
        border: terakhir
            ? null
            : const Border(bottom: BorderSide(color: Color(0xFFE5ECF4))),
      ),
      // Susunan sama seperti baris juara, tapi tanpa warna emas/perak/perunggu
      child: Row(children: [
        Container(
          width: 28.r,
          height: 28.r,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
              color: PeringkatColors.softBlue, shape: BoxShape.circle),
          child: Text('${item.rank}',
              style: TextStyle(
                  color: PeringkatColors.navy,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700)),
        ),
        SizedBox(width: 10.w),
        _Avatar(item: item, ukuran: 36.r, bg: PeringkatColors.softBlue),
        SizedBox(width: 10.w),
        Expanded(child: _NamaDesa(item)),
        SizedBox(width: 8.w),
        _Skor(item.poin),
      ]),
    );
  }
}

// =====================================================================
// KELOMPOK 3J: PeringkatPodiumCard (kartu podium di BERANDA)
// =====================================================================
// ---------------------------------------------------------------- KARTU PODIUM (BERANDA)
class PeringkatPodiumCard extends StatelessWidget {
  final PeringkatItem item;
  final double tinggi; // tinggi kartu; juara 1 lebih tinggi -> efek podium
  const PeringkatPodiumCard({super.key, required this.item, required this.tinggi});

  @override
  Widget build(BuildContext context) {
    final r = item.rank.clamp(1, 3);
    return Container(
      height: tinggi,
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      decoration: BoxDecoration(
        color: PeringkatColors.bg(r),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: PeringkatColors.stroke(r)),
      ),
      // Disusun ke bawah dan di tengah: nomor, nama, poin, tulisan "Poin"
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 24.r,
            height: 24.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: PeringkatColors.badge(r), shape: BoxShape.circle),
            child: Text('${item.rank}',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w800)),
          ),
          SizedBox(height: 6.h),
          Text(item.nama,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: PeringkatColors.navy)),
          SizedBox(height: 2.h),
          Text(formatPoin(item.poin), // angka poin besar
              style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w800,
                  color: PeringkatColors.navy)),
          Text('Poin',
              style: TextStyle(fontSize: 11.sp, color: PeringkatColors.grey)),
        ],
      ),
    );
  }
}

// =====================================================================
// KELOMPOK 3K: pilihPeriode (panel pilihan periode dari bawah layar)
// =====================================================================
// ---------------------------------------------------------------- PILIH PERIODE
// Fungsi biasa (bukan widget). Mengembalikan periode yang dipilih,
// atau null kalau panel ditutup tanpa memilih.
Future<PeringkatPeriode?> pilihPeriode(
    BuildContext context, PeringkatPeriode aktif) {
  return showModalBottomSheet<PeringkatPeriode>(
    // memunculkan panel dari bawah
    context: context,
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)), // sudut atas bulat
    ),
    builder: (_) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(
          padding: EdgeInsets.all(16.r),
          child: Text('Pilih periode',
              style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: PeringkatColors.navy)),
        ),
        // Satu ListTile untuk tiap periode (4 baris)
        for (final p in PeringkatPeriode.values)
          ListTile(
            title: Text(p.label,
                style: TextStyle(
                    // periode aktif dicetak lebih tebal
                    fontWeight: p == aktif ? FontWeight.w700 : FontWeight.w500,
                    color: PeringkatColors.navy)),
            subtitle: Text(p.rentang, style: TextStyle(fontSize: 12.sp)), // tanggalnya
            trailing: p == aktif
                ? const Icon(Icons.check_circle, color: PeringkatColors.navy) // centang
                : null,
            onTap: () => Navigator.pop(context, p), // tutup panel, kirim p sebagai hasil
          ),
        SizedBox(height: 8.h),
      ]),
    ),
  );
}
