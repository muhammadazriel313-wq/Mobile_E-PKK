// =====================================================================
// FILE 2: peringkat_controller.dart
// FUNGSI : "otak" fitur (GetX). Menyimpan pilihan pengguna, memanggil
//          API, mengisi daftar, mengelola loading dan error.
// =====================================================================

// =====================================================================
// KELOMPOK 2A: IMPORT, KELAS, DAN STATE
// =====================================================================
import 'dart:convert'; // untuk jsonDecode (teks JSON -> Map)
import 'package:dio/dio.dart'; // untuk menangkap DioException (error HTTP)
import 'package:epkk_nganjuk/core/api_helper.dart'; // klien HTTP proyek
import 'package:flutter/foundation.dart'; // untuk debugPrint
import 'package:get/get.dart'; // GetX (.obs, GetxController)
import 'peringkat_model.dart'; // model + enum dari file 1

// extends GetxController = kelas ini dikelola oleh GetX
class PeringkatController extends GetxController {
  // Alamat server mengikuti ApiHelper (lihat lib/core/api_helper.dart):
  // debug -> Laragon (artisan serve) atau XAMPP dicari otomatis, rilis -> hosting.
  final ApiHelper _api = ApiHelper(); // klien HTTP (privat karena awalan _)

  // .obs = variabel REAKTIF: kalau berubah, widget di dalam Obx tergambar ulang
  final jenis = PeringkatJenis.desa.obs; // Desa / Kecamatan yang dipilih
  final periode = PeringkatPeriode.tahunIni.obs; // periode (nanti ditimpa bulanIni)
  final items = <PeringkatItem>[].obs; // daftar hasil dari server
  final loading = false.obs; // true saat sedang memuat
  final error = RxnString(); // pesan gagal; RxnString = String reaktif boleh null

  int? limit; // isi 3 untuk beranda, null untuk halaman penuh

  // Penanda permintaan terbaru, supaya jawaban lama tidak menimpa yang baru
  int _permintaanKe = 0;

  // ===================================================================
  // KELOMPOK 2B: onInit DAN ganti
  // ===================================================================
  @override
  void onInit() {
    // onInit otomatis dipanggil saat controller dibuat
    super.onInit();
    muat(); // langsung ambil data dari server
  }

  // Dipanggil saat pengguna menekan Desa/Kecamatan atau memilih periode.
  // Parameter bernama + opsional (?), jadi boleh ganti salah satu atau keduanya.
  void ganti({PeringkatJenis? j, PeringkatPeriode? p}) {
    if (j != null) jenis.value = j; // ganti jenis kalau dikirim
    if (p != null) periode.value = p; // ganti periode kalau dikirim
    muat(); // ambil data baru sesuai pilihan
  }

  // ===================================================================
  // KELOMPOK 2C: muat() BAGIAN 1 - PERSIAPAN + PANGGIL API
  // ===================================================================
  Future<void> muat() async {
    // async = berjalan tanpa memblokir layar; await = menunggu jawaban
    final ini = ++_permintaanKe; // naikkan nomor urut, simpan nomor permintaan ini
    loading.value = true; // nyalakan indikator loading
    error.value = null; // hapus error lama

    // Tentukan alamat: /ranking/desa atau /ranking/kecamatan
    final path = jenis.value == PeringkatJenis.desa ? 'desa' : 'kecamatan';

    try {
      debugPrint('[PERINGKAT] GET ${ApiHelper.baseUrl}/ranking/$path'); // log debug
      final res = await _api.get(
        '/ranking/$path',
        queryParameters: {
          'periode': periode.value.kode, // contoh: ?periode=bulan_ini
          // collection-if: 'limit' hanya dimasukkan kalau limit tidak null
          if (limit != null) 'limit': '$limit',
        },
      );
      debugPrint('[PERINGKAT] status ${res.statusCode}'); // log kode status

      // PENJAGA: kalau sudah ada permintaan yang lebih baru, buang jawaban ini
      if (ini != _permintaanKe) return; // sudah ada permintaan yang lebih baru

      // ===============================================================
      // KELOMPOK 2D: muat() BAGIAN 2 - BACA JSON, ISI DAFTAR
      // ===============================================================
      // Data bisa datang sebagai teks (di-jsonDecode) atau sudah Map
      final body = res.data is String ? jsonDecode(res.data as String) : res.data;
      // Cari daftar di body['items'], lalu body['data']['items'], lalu kosong
      final raw = body['items'] ?? body['data']?['items'] ?? [];
      final list = raw as List; // pastikan bertipe List

      // assignAll = ganti seluruh isi items sekaligus -> Obx menggambar ulang
      items.assignAll(
        // tiap elemen JSON diubah jadi PeringkatItem lewat fromJson
        list.map((e) => PeringkatItem.fromJson(Map<String, dynamic>.from(e))),
      );

      // ===============================================================
      // KELOMPOK 2E: muat() BAGIAN 3 - ERROR DAN finally
      // ===============================================================
    } on DioException catch (e) {
      // Error jaringan / HTTP
      if (ini != _permintaanKe) return; // abaikan error dari permintaan lama
      debugPrint('[PERINGKAT] ERROR: $e');

      final kode = e.response?.statusCode; // kode status (500, 404, ...) atau null
      var pesan = kode != null
          ? 'Server membalas $kode' // ada kode -> server menjawab
          : 'Tidak dapat terhubung ke server'; // tidak ada -> tidak terhubung

      // Bila server mengirim pesan kesalahan (mis. dari Laravel), tampilkan
      // agar penyebab error 500 mudah dilacak.
      final data = e.response?.data;
      if (data is Map && data['message'] != null) {
        final m = data['message'].toString();
        // potong maksimal 220 karakter supaya tidak kepanjangan
        pesan += '\n${m.length > 220 ? '${m.substring(0, 220)}...' : m}';
      }

      // Simpan pesan lengkap + URL, lalu kosongkan daftar
      error.value = 'Gagal memuat peringkat.\n$pesan\n\nURL: ${e.requestOptions.uri}';
      items.clear();
    } catch (e) {
      // Error lain (mis. format JSON tak terduga)
      if (ini != _permintaanKe) return;
      debugPrint('[PERINGKAT] ERROR: $e');
      error.value = 'Gagal memuat peringkat.\n$e';
      items.clear();
    } finally {
      // finally SELALU jalan (sukses maupun gagal).
      // Loading dimatikan hanya kalau ini permintaan terbaru.
      if (ini == _permintaanKe) loading.value = false;
    }
  }
}
