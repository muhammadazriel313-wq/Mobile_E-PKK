import 'dart:async';
import 'dart:io';
import 'package:epkk_nganjuk/core/api_helper.dart';
import 'package:epkk_nganjuk/features/Riwayat/riwayat_model.dart';
import 'package:epkk_nganjuk/features/pages/pokja3/industri_rt/industri_rt_model.dart';
import 'package:epkk_nganjuk/features/pages/pokja3/tanah_pekarangan/tanah_pekarangan_model.dart';
import 'package:get/get.dart';

class RiwayatController extends GetxController {
  final ApiHelper apiHelper = ApiHelper();

  var riwayatList = <Laporan>[].obs;
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  static String normalisasiStatus(String status) {
    switch (status.trim().toLowerCase()) {
      case 'menunggu':
      case 'proses':
        return 'Proses';
      case 'revisi':
        return 'Revisi';
      case 'disetujui1':
        return 'Disetujui1';
      case 'disetujui2':
        return 'Disetujui2';
      case 'dibatalkan':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  /// Mengambil seluruh riwayat laporan dari `/riwayat` dan menggabungkannya
  /// dengan laporan kategori Pokja III (Industri Rumah Tangga & Tanah Pekarangan)
  /// agar tampil di satu kolom Riwayat serta terdeteksi oleh Notifikasi.
  static Future<RiwayatResponse> fetchAllRiwayat({
    required ApiHelper apiHelper,
    required String idUser,
    required String idRole,
    required String idOrganization,
  }) async {
    final response = await apiHelper.get(
      '/riwayat',
      queryParameters: {
        'user_id': idUser,
        'user_role': idRole,
        'user_org': idOrganization,
      },
    );

    final result = RiwayatResponse.fromJson(response.data);
    if (result.statusCode != 200) return result;

    final merged = List<Laporan>.from(result.data);

    if (idOrganization.trim() == '3') {
      final intRole = int.tryParse(idRole) ?? 0;
      final extraLists = await Future.wait([
        _fetchIndustriRt(apiHelper, idUser, intRole),
        _fetchTanahPekarangan(apiHelper, idUser, intRole),
      ]);
      for (final list in extraLists) {
        merged.addAll(list);
      }
      merged.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return RiwayatResponse(
      statusCode: result.statusCode,
      message: result.message,
      data: merged,
      error: result.error,
    );
  }

  static Future<List<Laporan>> _fetchIndustriRt(
    ApiHelper apiHelper,
    String idUser,
    int idRole,
  ) async {
    try {
      final res = await apiHelper.get(
        '/report/industri-rt/riwayat',
        queryParameters: {'id_user': idUser},
      );
      if (res.statusCode == 200 && res.data['statusCode'] == 200) {
        final rawList = res.data['data'] as List<dynamic>? ?? [];
        return rawList.map((raw) {
          final report =
              IndustriRtReport.fromJson(Map<String, dynamic>.from(raw));
          final preview = report.items.isEmpty
              ? 'Kategori Industri Rumah Tangga'
              : '${report.items.length} item (${report.items.first.kategori} • ${report.items.first.komoditi})';
          return Laporan(
            uuid: 'industri-rt-${report.id}',
            idUser: report.idUser,
            status: normalisasiStatus(report.status),
            createdAt: report.createdAt,
            idRole: idRole,
            idOrganization: 3,
            catatan: report.catatan,
            customTitle: 'Kategori Industri Rumah Tangga #${report.id}',
            customSubtitle: preview,
            extraDetail: {
              'jenis': 'Kategori Industri Rumah Tangga',
              'id': report.id,
              'status': normalisasiStatus(report.status),
              'catatan': report.catatan,
              'created_at': report.createdAt.toIso8601String(),
              'items': report.items
                  .map((e) => {
                        'kategori': e.kategori,
                        'komoditi': e.komoditi,
                        'volume': e.volume,
                      })
                  .toList(),
            },
          );
        }).toList();
      }
    } catch (_) {}
    return const [];
  }

  static Future<List<Laporan>> _fetchTanahPekarangan(
    ApiHelper apiHelper,
    String idUser,
    int idRole,
  ) async {
    try {
      final res = await apiHelper.get(
        '/report/tanah-pekarangan/riwayat',
        queryParameters: {'id_user': idUser},
      );
      if (res.statusCode == 200 && res.data['statusCode'] == 200) {
        final rawList = res.data['data'] as List<dynamic>? ?? [];
        return rawList.map((raw) {
          final report =
              TanahPekaranganReport.fromJson(Map<String, dynamic>.from(raw));
          final preview = report.items.isEmpty
              ? 'Tanah Pekarangan / AKU HATINYA PKK'
              : '${report.items.length} item (${report.items.first.kategori} • ${report.items.first.komoditi})';
          return Laporan(
            uuid: 'tanah-pekarangan-${report.id}',
            idUser: report.idUser,
            status: normalisasiStatus(report.status),
            createdAt: report.createdAt,
            idRole: idRole,
            idOrganization: 3,
            catatan: report.catatan,
            customTitle: 'Tanah Pekarangan / AKU HATINYA PKK #${report.id}',
            customSubtitle: preview,
            extraDetail: {
              'jenis': 'Tanah Pekarangan / AKU HATINYA PKK',
              'id': report.id,
              'status': normalisasiStatus(report.status),
              'catatan': report.catatan,
              'created_at': report.createdAt.toIso8601String(),
              'items': report.items
                  .map((e) => {
                        'kategori': e.kategori,
                        'komoditi': e.komoditi,
                        'jumlah': e.jumlah,
                      })
                  .toList(),
            },
          );
        }).toList();
      }
    } catch (_) {}
    return const [];
  }

  // ========================
  // GET RIWAYAT
  // ========================
  Future<void> loadRiwayat({
    required String idUser,
    required String idRole,
    required String idOrganization,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await fetchAllRiwayat(
        apiHelper: apiHelper,
        idUser: idUser,
        idRole: idRole,
        idOrganization: idOrganization,
      );

      if (result.statusCode == 200) {
        riwayatList.assignAll(result.data);
      } else {
        errorMessage.value = result.message;
      }
    } on SocketException {
      errorMessage.value = 'Tidak ada koneksi internet';
    } on TimeoutException {
      errorMessage.value = 'Server tidak merespons';
    } catch (e) {
      errorMessage.value = 'Gagal memuat riwayat';
      print("ERROR RIWAYAT: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
