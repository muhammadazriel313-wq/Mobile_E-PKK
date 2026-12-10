// =====================================================================
// FILE 4: peringkat_home_section.dart
// FUNGSI : bagian peringkat di BERANDA (judul + "Lihat Semua" + podium 3).
// =====================================================================

// =====================================================================
// KELOMPOK 4A: IMPORT, KELAS, initState
// =====================================================================
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart'; // untuk menampilkan ikon .svg
import 'package:get/get.dart';
import 'peringkat_controller.dart';
import 'peringkat_model.dart';
import 'peringkat_widgets.dart';

/// Taruh di home_screen.dart (sudah terpasang di bawah tombol layanan).
// StatefulWidget = widget yang punya state (butuh initState dll)
class PeringkatHomeSection extends StatefulWidget {
  /// desa -> podium desa, kecamatan -> podium kecamatan
  final PeringkatJenis jenis; // dikirim dari home_screen (akun desa/kecamatan)
  const PeringkatHomeSection({super.key, this.jenis = PeringkatJenis.desa});

  @override
  State<PeringkatHomeSection> createState() => _PeringkatHomeSectionState();
}

class _PeringkatHomeSectionState extends State<PeringkatHomeSection> {
  late final PeringkatController c; // late = diisi nanti (di initState)

  @override
  void initState() {
    // initState berjalan SEKALI saat widget pertama dibuat
    super.initState();
    c = Get.put(
      // Get.put = membuat controller dan mendaftarkannya ke GetX
      PeringkatController()
        ..limit = 3 // .. = atur properti objek yang baru dibuat; beranda cuma 3
        ..jenis.value = widget.jenis // desa/kecamatan sesuai akun
        ..periode.value = PeringkatPeriode.bulanIni, // menimpa nilai awal tahunIni
      tag: 'beranda', // tag membedakan dari controller layar penuh ('penuh')
    );
    // controller bisa sudah ada dari sebelumnya -> pastikan jenisnya cocok
    if (c.jenis.value != widget.jenis) c.ganti(j: widget.jenis);
  }

  // Dipanggil kalau induk mengirim nilai baru (mis. jenis berubah)
  @override
  void didUpdateWidget(covariant PeringkatHomeSection old) {
    super.didUpdateWidget(old);
    if (old.jenis != widget.jenis) c.ganti(j: widget.jenis);
  }

  // ===================================================================
  // KELOMPOK 4B: build() - JUDUL + TOMBOL "LIHAT SEMUA"
  // ===================================================================
  @override
  Widget build(BuildContext context) {
    // Column: susunan ke bawah (judul, jarak, podium)
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // ================= JUDUL =================
      Row(children: [
        ExcludeSemantics(
          // ikon dekoratif, tidak dibacakan pembaca layar
          child: SvgPicture.asset(
            'assets/icons/ic_trophy.svg', // ikon piala
            width: 22.r,
            height: 22.r,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          // Obx: teks tergambar ulang otomatis kalau periode berubah
          child: Obx(() => Text('Peringkat ${c.periode.value.label}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: PeringkatColors.navy))),
        ),
        InkWell(
          // Pindah ke layar penuh lewat rute '/peringkat'; kirim jenis sebagai argumen
          onTap: () => Get.toNamed('/peringkat',
              arguments: {'jenis': widget.jenis.name}),
          child: Row(children: [
            Text('Lihat Semua',
                style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2B7BD1))),
            Icon(Icons.chevron_right_rounded,
                size: 20.r, color: const Color(0xFF2B7BD1)),
          ]),
        ),
      ]),
      SizedBox(height: 12.h),

      // ================================================================
      // KELOMPOK 4C: PODIUM (loading / error / kosong / podium 2-1-3)
      // ================================================================
      // ================= PODIUM =================
      Obx(() {
        // Kasus 1: sedang memuat -> lingkaran loading
        if (c.loading.value) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 24.h),
            child: const Center(
                child: CircularProgressIndicator(color: PeringkatColors.navy)),
          );
        }
        // Kasus 2: error -> tampilkan pesan, ketuk untuk memuat ulang
        if (c.error.value != null) {
          return InkWell(
            onTap: c.muat, // ketuk = panggil muat() lagi
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: Text('${c.error.value}\n\nKetuk untuk coba lagi.',
                  style: TextStyle(fontSize: 12.sp)),
            ),
          );
        }

        // Fungsi kecil: cari item yang rank-nya r (null kalau tidak ada)
        PeringkatItem? ke(int r) =>
            c.items.firstWhereOrNull((e) => e.rank == r);
        final p1 = ke(1), p2 = ke(2), p3 = ke(3); // juara 1, 2, 3
        // Kasus 3: ketiganya kosong -> tampilkan teks
        if (p1 == null && p2 == null && p3 == null) {
          return const Text('Belum ada data peringkat.');
        }

        // slot: satu kolom podium. Kalau datanya kosong, isi ruang kosong
        // setinggi sama supaya posisi tetap rapi.
        Widget slot(PeringkatItem? it, double tinggi) => Expanded(
              child: it == null
                  ? SizedBox(height: tinggi)
                  : PeringkatPodiumCard(item: it, tinggi: tinggi),
            );

        // Susunan podium: 2 - 1 - 3 (juara 1 di tengah dan paling tinggi)
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end, // rata bawah -> efek podium
          children: [
            slot(p2, 104.h), // juara 2 (kiri)
            SizedBox(width: 10.w),
            slot(p1, 122.h), // juara 1 (tengah, paling tinggi)
            SizedBox(width: 10.w),
            slot(p3, 104.h), // juara 3 (kanan)
          ],
        );
      }),
    ]);
  }
}
