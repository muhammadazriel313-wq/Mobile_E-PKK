// =====================================================================
// FILE 5: peringkat_screen.dart
// FUNGSI : layar PENUH peringkat (header, toggle Desa/Kecamatan,
//          kartu periode, kotak 3 teratas, daftar peringkat 4 ke bawah).
// =====================================================================

// =====================================================================
// KELOMPOK 5A: IMPORT, KELAS, DAN PEMBUATAN CONTROLLER
// =====================================================================
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'peringkat_controller.dart';
import 'peringkat_model.dart';
import 'peringkat_widgets.dart';

class PeringkatScreen extends StatelessWidget {
  const PeringkatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get.arguments = data yang dikirim saat Get.toNamed('/peringkat', arguments: ...)
    final args = Get.arguments;
    // Kalau argumen jenis == 'kecamatan' mulai dari Kecamatan, selain itu Desa
    final awal = (args is Map && args['jenis'] == 'kecamatan')
        ? PeringkatJenis.kecamatan
        : PeringkatJenis.desa;

    // Buat controller BARU khusus layar penuh (tag 'penuh');
    // limit tidak diisi (null) -> semua daftar dimuat
    final c = Get.put(
      PeringkatController()
        ..jenis.value = awal
        ..periode.value = PeringkatPeriode.bulanIni, // menimpa nilai awal tahunIni
      tag: 'penuh',
    );

    // ===================================================================
    // KELOMPOK 5B: KERANGKA LAYAR + HEADER BIRU
    // ===================================================================
    return Scaffold(
      backgroundColor: PeringkatColors.biru,
      body: Container(
        // Latar gradasi biru (atas & bawah sama -> tampak polos)
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [PeringkatColors.headerTop, PeringkatColors.headerBottom],
          ),
        ),
        child: Column(children: [
          // ================= HEADER =================
          SafeArea(
            // SafeArea: hindari area notch/status bar
            bottom: false, // bagian bawah tidak perlu
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 20.h),
              child: Row(children: [
                InkWell(
                  onTap: () => Get.back(), // tombol kembali
                  borderRadius: BorderRadius.circular(20.r),
                  child: Padding(
                    padding: EdgeInsets.all(4.r),
                    child: Icon(Icons.arrow_back_rounded,
                        color: Colors.white, size: 26.r),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text('Peringkat', // judul layar
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700)),
                ),
                // Logo PKK di pojok kanan atas
                Image.asset('assets/images/logo_pkk.png',
                    width: 36.r, height: 36.r),
              ]),
            ),
          ),

          // ===============================================================
          // KELOMPOK 5C: KONTEN PUTIH (toggle, kartu periode, isi)
          // ===============================================================
          // ================= KONTEN PUTIH =================
          Expanded(
            // mengambil sisa tinggi layar
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                // hanya sudut atas yang melengkung
                borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
              ),
              child: Column(children: [
                // --- Tombol Desa / Kecamatan ---
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
                  child: Obx(() => PeringkatToggle(
                        aktif: c.jenis.value, // tombol mana yang aktif
                        onChanged: (j) => c.ganti(j: j), // ganti jenis lalu muat ulang
                      )),
                ),
                // --- Kartu periode + ikon kalender ---
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 14.h),
                  child: Obx(() => PeringkatPeriodeCard(
                        periode: c.periode.value,
                        onTap: () async {
                          // buka panel pilihan periode, tunggu hasilnya
                          final p = await pilihPeriode(context, c.periode.value);
                          // p null = panel ditutup tanpa memilih
                          if (p != null) c.ganti(p: p);
                        },
                      )),
                ),
                // --- Isi utama (daftar) mengambil sisa tinggi ---
                Expanded(child: Obx(() => _isi(c))),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  // ===================================================================
  // KELOMPOK 5D: _isi() - MEMILIH TAMPILAN (loading/error/kosong/daftar)
  // ===================================================================
  Widget _isi(PeringkatController c) {
    // Kasus 1: sedang memuat
    if (c.loading.value) {
      return const Center(
          child: CircularProgressIndicator(color: PeringkatColors.navy));
    }
    // Kasus 2: error -> pesan + tombol "Coba lagi"
    if (c.error.value != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24.r),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(c.error.value!, textAlign: TextAlign.center), // ! = pasti tidak null
            TextButton(onPressed: c.muat, child: const Text('Coba lagi')),
          ]),
        ),
      );
    }
    // Kasus 3: daftar kosong
    if (c.items.isEmpty) {
      return const Center(child: Text('Belum ada data peringkat.'));
    }

    // Pisahkan: juara 1-3 untuk kotak berwarna, sisanya (4 ke bawah) baris polos
    final top = c.items.where((e) => e.rank >= 1 && e.rank <= 3).toList();
    final sisa = c.items.where((e) => e.rank > 3).toList();

    // ===================================================================
    // KELOMPOK 5E: DAFTAR YANG BISA DITARIK UNTUK MEMUAT ULANG
    // ===================================================================
    return RefreshIndicator(
      onRefresh: c.muat, // tarik ke bawah -> panggil muat() lagi
      color: PeringkatColors.navy,
      child: ListView(
        // AlwaysScrollable: tetap bisa ditarik walau isinya sedikit
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
        children: [
          // Kotak juara 1-3 (kalau ada)
          if (top.isNotEmpty) PeringkatTopBox(items: top),
          // Jarak antara kotak juara dan daftar (kalau keduanya ada)
          if (top.isNotEmpty && sisa.isNotEmpty) SizedBox(height: 8.h),
          // for di dalam list: satu baris polos untuk tiap peringkat 4 ke bawah.
          // terakhir = true di baris paling bawah (garis pemisah dihilangkan)
          for (var i = 0; i < sisa.length; i++)
            PeringkatPlainRow(item: sisa[i], terakhir: i == sisa.length - 1),
        ],
      ),
    );
  }
}
