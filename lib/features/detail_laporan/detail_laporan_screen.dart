import 'package:epkk_nganjuk/common/colors.dart';
import 'package:epkk_nganjuk/core/jabatan_options.dart';
import 'package:epkk_nganjuk/features/detail_laporan/detail_laporan_controller.dart';
import 'package:epkk_nganjuk/features/detail_laporan/edit_laporan_screen.dart';
import 'package:epkk_nganjuk/features/detail_laporan/pokja1/pokja1_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class DetailLaporanScreen extends StatelessWidget {
  final String uuid;
  final String title;
  final String subtitle;
  final String status;
  final DateTime createdAt;
  final int idOrganization;
  final Map<String, dynamic>? extraDetail;

  const DetailLaporanScreen({
    super.key,
    required this.uuid,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.createdAt,
    required this.idOrganization,
    this.extraDetail,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DetailLaporanController());

    if (extraDetail == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.loadDetailLaporan(uuid: uuid, orgId: idOrganization);
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,

        centerTitle: true,

        title: Text(
          'Detail Laporan',

          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),

        actions: [
          if (extraDetail == null)
            // Tombol aksi mengikuti hak akses dari server (bisa_diedit,
            // bisa_dibatalkan). Status 'Menunggu' di server tampil sebagai
            // 'Proses' di mobile, jadi tombol tidak boleh hanya melihat status.
            Obx(() {
              final data = controller.laporanDetail;
              final sudahMuat = data.isNotEmpty;
              final bisaDiedit = sudahMuat
                  ? data['bisa_diedit'] == true
                  : (status == 'Proses' || status == 'Revisi');
              final bisaDibatalkan = sudahMuat
                  ? data['bisa_dibatalkan'] == true
                  : status == 'Proses';

              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (bisaDiedit)
                    IconButton(
                      tooltip: 'Edit laporan',
                      icon: Icon(Icons.edit_rounded, size: 22.sp),
                      onPressed: () => _navigateToEditScreen(context),
                    ),
                  if (bisaDibatalkan)
                    IconButton(
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        size: 22.sp,
                        color: Colors.red.shade400,
                      ),
                      onPressed: () => _showCancelDialog(context),
                    ),
                ],
              );
            }),
        ],
      ),

      // Laporan yang boleh dikirim ulang (Revisi/Ditolak) di server:
      // tombol Kirim Ulang di bagian bawah
      bottomNavigationBar: extraDetail != null
          ? null
          : Obx(() {
              final data = controller.laporanDetail;
              final sudahMuat = data.isNotEmpty;
              final bisaKirimUlang = sudahMuat
                  ? data['bisa_dikirim_ulang'] == true
                  : status == 'Revisi';

              return bisaKirimUlang
                  ? _buildKirimUlangBar(context, controller)
                  : const SizedBox.shrink();
            }),

      body: extraDetail != null
          ? SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoCard(context),
                  SizedBox(height: 20.h),
                  _buildCatatanAdminCard(extraDetail!),
                  _buildExtraItemsDetail(extraDetail!),
                ],
              ),
            )
          : Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.isNotEmpty) {
          return Center(child: Text(controller.errorMessage.value));
        }

        return SingleChildScrollView(
          padding: EdgeInsets.all(16.w),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              _buildInfoCard(context),

              SizedBox(height: 20.h),

              _buildCatatanAdminCard(controller.laporanDetail.value),

              _buildDetailFields(controller.laporanDetail.value),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    return Container(
      width: double.infinity,

      padding: EdgeInsets.all(18.w),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(22.r),

        border: Border.all(color: const Color(0xFFE7EDF3)),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          /// POKJA / BIDANG (di atas, dengan ikon folder)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Icon(
                Icons.folder_open_rounded,

                size: 22.sp,

                color: BrandColors.brandPrimary500,
              ),

              SizedBox(width: 8.w),

              Expanded(
                child: Text(
                  subtitle,

                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 6.h),

          /// KODE LAPORAN (di bawah)
          Text(
            title,

            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade700,
              height: 1.5,
            ),
          ),

          SizedBox(height: 14.h),

          /// STATUS + DATE
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),

                decoration: BoxDecoration(
                  color: _getStatusColor(status),

                  borderRadius: BorderRadius.circular(100.r),
                ),

                child: Text(
                  _getStatusLabel(status),

                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    color: _getStatusTextColor(status),
                  ),
                ),
              ),

              SizedBox(width: 10.w),

              Expanded(
                child: Text(
                  DateFormat('dd MMM yyyy').format(createdAt),

                  textAlign: TextAlign.end,

                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPokja1DetailFields(Map<String, dynamic> data) {
    final fields = Pokja1Config.getFieldsForUuid(uuid);
    final List<Widget> children = [];
    String? currentSection;

    for (final field in fields) {
      if (field.section != null && field.section != currentSection) {
        currentSection = field.section;
        children.add(
          Padding(
            padding: EdgeInsets.only(top: children.isEmpty ? 0 : 12.h, bottom: 10.h),
            child: Text(
              currentSection!,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1F2937),
              ),
            ),
          ),
        );
      }

      final rawValue = data[field.key];
      final displayValue = (rawValue == null || rawValue.toString().trim().isEmpty)
          ? '-'
          : rawValue.toString().trim();

      children.add(
        Container(
          width: double.infinity,
          margin: EdgeInsets.only(bottom: 14.h),
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: const Color(0xFFE7EDF3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                field.label,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                displayValue,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Tampilkan updated_at di paling bawah setelah semua field form
    children.add(_buildUpdatedAtCard(data));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  // Waktu pembaruan terakhir selalu ditaruh paling bawah untuk semua jenis
  // laporan, supaya urutan informasi di layar detail konsisten.
  Widget _buildUpdatedAtCard(Map<String, dynamic> data) {
    final rawUpdatedAt = data['updated_at'];
    String formattedUpdatedAt = '-';
    if (rawUpdatedAt != null) {
      final parsedDate = DateTime.tryParse(rawUpdatedAt.toString());
      if (parsedDate != null) {
        formattedUpdatedAt = DateFormat('dd-MM-yyyy HH:mm').format(parsedDate);
      } else {
        formattedUpdatedAt = rawUpdatedAt.toString();
      }
    }

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: const Color(0xFFE7EDF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Terakhir diperbarui',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            formattedUpdatedAt,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // Catatan revisi yang diisi admin di website. Hanya tampil (tidak bisa
  // diedit dari mobile) supaya desa bisa membaca alasan perbaikan.
  Widget _buildCatatanAdminCard(Map<String, dynamic> data) {
    final catatan = (data['catatan'] ?? '').toString().trim();

    if (catatan.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,

      margin: EdgeInsets.only(bottom: 16.h),

      padding: EdgeInsets.all(14.w),

      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),

        borderRadius: BorderRadius.circular(18.r),

        border: Border.all(color: const Color(0xFFFED7AA)),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Icon(
                Icons.sticky_note_2_outlined,

                size: 16.sp,

                color: const Color(0xFFC2410C),
              ),

              SizedBox(width: 6.w),

              Text(
                'Catatan dari Admin',

                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFC2410C),
                ),
              ),
            ],
          ),

          SizedBox(height: 8.h),

          Text(
            catatan,

            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailFields(Map<String, dynamic> data) {
    if (Pokja1Config.isPokja1(uuid)) {
      return _buildPokja1DetailFields(data);
    }

    final hiddenFields = [
      'uuid',
      'id_user',
      'id_kader_pokja1',
      'id_pokja1_bidang1',
      'id_pokja1_bidang2',
      'id_pokja2_bidang1',
      'id_pokja2_bidang2',
      'id_kader_pokja3',
      'id_pokja3_bidang1',
      'id_pokja3_bidang2',
      'id_pokja3_bidang3',
      'id_kader_pokja4',
      'id_pokja4_bidang1',
      'id_pokja4_bidang2',
      'id_pokja4_bidang3',
      'id_laporan_umum',
      'status',
      'created_at',
      // Ditampilkan paling bawah lewat _buildUpdatedAtCard
      'updated_at',
      'id_role',
      'id_organization',
      // Kolom relasi wilayah hanya berupa angka ID, bukan isi laporan
      'kecamatan_id',
      'desa_id',
      // Catatan admin ditampilkan di kartu khusus, bukan sebagai field biasa
      'catatan',
      // Penanda hak aksi dari server, bukan isi laporan
      'bisa_diedit',
      'bisa_dikirim_ulang',
      'bisa_dibatalkan',
    ];

    final displayData = Map.from(data)
      ..removeWhere(
        (key, value) =>
            hiddenFields.contains(key) ||
            // Jabatan hanya untuk akun Bidang Umum
            (key == 'jabatan' &&
                idOrganization.toString() != kIdOrganisasiBidangUmum),
      );

    return Column(
      children: [
        ...displayData.entries.map((entry) {
          // Foto kegiatan (khusus Kegiatan)
          if (entry.key == 'gambar_url') {
            return _buildFotoCard(entry.value?.toString());
          }

          return Container(
            width: double.infinity,

            margin: EdgeInsets.only(bottom: 14.h),

            padding: EdgeInsets.all(14.w),

            decoration: BoxDecoration(
              color: Colors.white,

              borderRadius: BorderRadius.circular(18.r),

              border: Border.all(color: const Color(0xFFE7EDF3)),
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  _getFieldLabel(
                    entry.key,
                    isKegiatan: data.containsKey('gambar_url'),
                  ),

                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),

                SizedBox(height: 8.h),

                Text(
                  _formatFieldValue(entry.key, entry.value),

                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          );
        }),
        _buildUpdatedAtCard(data),
      ],
    );
  }

  Widget _buildFotoCard(String? url) {
    if (url == null || url.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,

      margin: EdgeInsets.only(bottom: 14.h),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(18.r),

        border: Border.all(color: const Color(0xFFE7EDF3)),
      ),

      child: ClipRRect(
        borderRadius: BorderRadius.circular(18.r),

        child: Image.network(
          url,

          fit: BoxFit.cover,

          // Di web, gambar lintas-origin diblokir CORS saat di-fetch.
          // Fallback ini memakai elemen <img> browser supaya foto tetap tampil.
          webHtmlElementStrategy: WebHtmlElementStrategy.fallback,

          errorBuilder: (context, error, stackTrace) => Padding(
            padding: EdgeInsets.all(20.w),

            child: Text(
              'Foto tidak dapat ditampilkan',

              textAlign: TextAlign.center,

              style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600),
            ),
          ),
        ),
      ),
    );
  }

  String _formatFieldValue(String key, dynamic value) {
    final text = value?.toString() ?? '';

    // Nama peserta: satu nama per baris -> tampil bernomor
    if (key == 'nama_peserta') {
      final names = text
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      if (names.isEmpty) return '-';

      return names
          .asMap()
          .entries
          .map((e) => '${e.key + 1}. ${e.value}')
          .join('\n');
    }

    return text.isEmpty ? '-' : text;
  }

  String _getFieldLabel(String fieldName, {bool isKegiatan = false}) {
    switch (fieldName) {
      case 'nama_kegiatan':
        return isKegiatan ? 'Uraian Kegiatan' : 'Nama Kegiatan';

      case 'lokasi':
        return isKegiatan ? 'Tempat Kegiatan' : 'Lokasi';

      case 'jabatan':
        return 'Jabatan';

      case 'nama_peserta':
        return 'Nama Peserta';

      case 'nama_kader':
        return 'Nama Kader';

      case 'jumlah_kegiatan':
        return 'Jumlah Kegiatan';

      case 'keterangan':
        return 'Keterangan';

      default:
        return fieldName.replaceAll('_', ' ').capitalizeFirst ?? fieldName;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'Proses':
        return 'Sedang Diproses';

      case 'Disetujui1':
        return 'Disetujui Kecamatan';

      case 'Disetujui2':
        return 'Disetujui Kabupaten';

      case 'Dibatalkan':
        return 'Dibatalkan';

      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Proses':
        return Colors.orange.shade100;

      case 'Disetujui1':
      case 'Disetujui2':
        return Colors.green.shade100;

      case 'Dibatalkan':
      case 'Revisi':
        return Colors.red.shade100;

      default:
        return Colors.grey.shade200;
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status) {
      case 'Proses':
        return Colors.orange.shade800;

      case 'Disetujui1':
      case 'Disetujui2':
        return Colors.green.shade800;

      case 'Dibatalkan':
      case 'Revisi':
        return Colors.red.shade800;

      default:
        return Colors.grey.shade700;
    }
  }

  void _navigateToEditScreen(BuildContext context) async {
    final controller = Get.find<DetailLaporanController>();

    final result = await Navigator.push(
      context,

      MaterialPageRoute(
        builder: (context) => EditLaporanScreen(
          uuid: uuid,
          orgId: idOrganization,

          initialData: Map.from(controller.laporanDetail.value),
        ),
      ),
    );

    if (result == true) {
      controller.loadDetailLaporan(uuid: uuid, orgId: idOrganization);
    }
  }

  // ================= KIRIM ULANG =================
  Widget _buildKirimUlangBar(
    BuildContext context,
    DetailLaporanController controller,
  ) {
    return SafeArea(
      child: Container(
        padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 12.h),

        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE7EDF3))),
        ),

        child: Obx(
          () => SizedBox(
            width: double.infinity,
            height: 52.h,

            child: ElevatedButton.icon(
              onPressed: controller.isSending.value
                  ? null
                  : () => _showKirimUlangDialog(context),

              icon: controller.isSending.value
                  ? SizedBox(
                      width: 18.w,
                      height: 18.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(Icons.send_rounded, size: 20.sp),

              label: Text(
                controller.isSending.value ? 'Mengirim...' : 'Kirim Ulang',
                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w700),
              ),

              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: BrandColors.brandPrimary500,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showKirimUlangDialog(BuildContext context) {
    showDialog(
      context: context,

      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18.r),
        ),

        title: const Text('Kirim Ulang Laporan'),

        content: const Text(
          'Pastikan isian laporan sudah diperbaiki. Laporan akan dikirim '
          'kembali untuk diperiksa.',
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),

            child: const Text('Batal'),
          ),

          TextButton(
            onPressed: () {
              Navigator.pop(context);

              _processKirimUlang(context);
            },

            child: const Text('Ya, Kirim'),
          ),
        ],
      ),
    );
  }

  void _processKirimUlang(BuildContext context) async {
    final controller = Get.find<DetailLaporanController>();

    try {
      await controller.kirimUlangLaporan(uuid: uuid, orgId: idOrganization);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laporan berhasil dikirim ulang')),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!context.mounted) return;

      final pesan = e.toString().replaceFirst('Exception: ', '');

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal mengirim ulang: $pesan')));
    }
  }

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,

      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18.r),
        ),

        title: const Text('Batalkan Laporan'),

        content: const Text('Apakah Anda yakin ingin membatalkan laporan ini?'),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),

            child: const Text('Tidak'),
          ),

          TextButton(
            onPressed: () {
              Navigator.pop(context);

              _processCancellation(context);
            },

            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );
  }

  Widget _buildExtraItemsDetail(Map<String, dynamic> detail) {
    final items = (detail['items'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    if (items.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Text(
          'Tidak ada item tercatat.',
          style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade600),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(items.length, (index) {
        final item = items[index];
        final metricLabel = item.containsKey('volume') ? 'Volume' : 'Jumlah';
        final metricValue =
            item['volume']?.toString() ?? item['jumlah']?.toString() ?? '-';
        return Container(
          width: double.infinity,
          margin: EdgeInsets.only(bottom: 12.h),
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: const Color(0xFFE7EDF3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Item #${index + 1}',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: BrandColors.brandPrimary500,
                ),
              ),
              SizedBox(height: 8.h),
              _buildExtraRow('Kategori', item['kategori']?.toString() ?? '-'),
              SizedBox(height: 4.h),
              _buildExtraRow('Komoditi', item['komoditi']?.toString() ?? '-'),
              SizedBox(height: 4.h),
              _buildExtraRow(metricLabel, metricValue),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildExtraRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90.w,
          child: Text(
            label,
            style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  void _processCancellation(BuildContext context) async {
    final controller = Get.find<DetailLaporanController>();

    try {
      await controller.cancelLaporan(uuid: uuid, orgId: idOrganization);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laporan berhasil dibatalkan')),
      );

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal membatalkan: $e')));
    }
  }
}
