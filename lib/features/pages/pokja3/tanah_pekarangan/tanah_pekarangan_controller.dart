import 'package:dio/dio.dart';
import 'package:epkk_nganjuk/core/api_helper.dart';
import 'package:epkk_nganjuk/features/notifikasi/notifikasi_controller.dart';
import 'package:epkk_nganjuk/features/pages/pokja3/tanah_pekarangan/tanah_pekarangan_model.dart';
import 'package:epkk_nganjuk/services/preferences/preferences_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TanahPekaranganController extends GetxController {
  final ApiHelper apiHelper = ApiHelper();

  var isSubmitting = false.obs;
  var isLoadingRiwayat = false.obs;
  var errorMessage = ''.obs;
  var riwayatList = <TanahPekaranganReport>[].obs;

  Future<bool> submitTanahPekarangan({
    required List<TanahPekaranganItem> items,
  }) async {
    try {
      isSubmitting.value = true;
      errorMessage.value = '';

      final user = await PreferencesService.getUser();
      if (user == null) {
        Get.snackbar(
          'Gagal',
          'Sesi pengguna tidak ditemukan. Silakan login ulang.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }

      final isKecamatan =
          (user.role?.name ?? '').toLowerCase().contains('kecamatan') ||
          user.role?.id == '2';

      final int? idUser = int.tryParse(user.id);
      final int? kecamatanId = int.tryParse(user.subdistrict?.id ?? '');
      final rawVillageId = user.village?.id ?? '';
      final int? desaId = (isKecamatan || rawVillageId.isEmpty || rawVillageId == '0')
          ? null
          : int.tryParse(rawVillageId);

      final payload = {
        'id_user': idUser ?? user.id,
        'kecamatan_id': kecamatanId,
        'desa_id': desaId,
        'items': items.map((e) => e.toJson()).toList(),
      };

      final response = await apiHelper.post(
        '/report/tanah-pekarangan',
        data: payload,
      );

      if (response.statusCode == 200 && response.data['statusCode'] == 200) {
        if (Get.isRegistered<NotifikasiController>()) {
          Get.find<NotifikasiController>().sinkron();
        }
        Get.snackbar(
          'Berhasil',
          response.data['message']?.toString() ?? 'Data berhasil terkirim',
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFF3F8FC1),
          colorText: Colors.white,
          margin: const EdgeInsets.all(12),
          borderRadius: 12,
        );
        return true;
      }

      final msg =
          response.data['message']?.toString() ?? 'Gagal mengirim laporan';
      errorMessage.value = msg;
      Get.snackbar(
        'Gagal',
        msg,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } catch (e) {
      final msg = ApiHelper.pesanGalat(e);
      errorMessage.value = msg;
      Get.snackbar(
        'Error',
        msg,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> loadRiwayat() async {
    try {
      isLoadingRiwayat.value = true;
      errorMessage.value = '';

      final user = await PreferencesService.getUser();
      if (user == null) {
        errorMessage.value = 'Sesi pengguna tidak ditemukan.';
        return;
      }

      final response = await apiHelper.get(
        '/report/tanah-pekarangan/riwayat',
        queryParameters: {'id_user': user.id},
      );

      if (response.statusCode == 200 && response.data['statusCode'] == 200) {
        final rawList = response.data['data'] as List<dynamic>? ?? [];
        riwayatList.assignAll(
          rawList
              .map(
                (e) => TanahPekaranganReport.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList(),
        );
      } else {
        errorMessage.value =
            response.data['message']?.toString() ?? 'Gagal memuat riwayat';
      }
    } on DioException catch (e) {
      errorMessage.value = ApiHelper.pesanGalat(e);
    } catch (e) {
      errorMessage.value = 'Gagal memuat riwayat laporan.';
    } finally {
      isLoadingRiwayat.value = false;
    }
  }
}
