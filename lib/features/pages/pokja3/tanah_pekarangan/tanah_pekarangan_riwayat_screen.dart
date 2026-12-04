import 'package:epkk_nganjuk/common/appbar/custom_appbar.dart';
import 'package:epkk_nganjuk/common/colors.dart';
import 'package:epkk_nganjuk/common/typography.dart';
import 'package:epkk_nganjuk/features/pages/pokja3/tanah_pekarangan/tanah_pekarangan_controller.dart';
import 'package:epkk_nganjuk/features/pages/pokja3/tanah_pekarangan/tanah_pekarangan_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class TanahPekaranganRiwayatScreen extends StatefulWidget {
  const TanahPekaranganRiwayatScreen({super.key});

  @override
  State<TanahPekaranganRiwayatScreen> createState() =>
      _TanahPekaranganRiwayatScreenState();
}

class _TanahPekaranganRiwayatScreenState
    extends State<TanahPekaranganRiwayatScreen> {
  final TanahPekaranganController controller =
      Get.put(TanahPekaranganController());
  String _selectedStatus = 'Semua';

  final List<String> _statusFilters = const [
    'Semua',
    'Menunggu',
    'Revisi',
    'Disetujui1',
    'Disetujui2',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadRiwayat();
    });
  }

  Color _statusBgColor(String status) {
    switch (status.toLowerCase()) {
      case 'menunggu':
      case 'proses':
        return Colors.orange.shade100;
      case 'revisi':
        return Colors.red.shade100;
      case 'disetujui1':
        return Colors.blue.shade100;
      case 'disetujui2':
        return Colors.green.shade100;
      default:
        return Colors.grey.shade200;
    }
  }

  Color _statusTextColor(String status) {
    switch (status.toLowerCase()) {
      case 'menunggu':
      case 'proses':
        return Colors.orange.shade800;
      case 'revisi':
        return Colors.red.shade800;
      case 'disetujui1':
        return Colors.blue.shade800;
      case 'disetujui2':
        return Colors.green.shade800;
      default:
        return Colors.grey.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBarPrimary(
        title: 'Riwayat Tanah Pekarangan',
        onBack: () => Get.back(),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 12.w),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _statusFilters.map((status) {
                  final isSelected = _selectedStatus == status;
                  return Padding(
                    padding: EdgeInsets.only(right: 8.w),
                    child: ChoiceChip(
                      label: Text(status),
                      selected: isSelected,
                      selectedColor: const Color(0xFF3F8FC1),
                      backgroundColor: Colors.grey.shade100,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : TextColors.grey700,
                        fontWeight: FontWeight.w600,
                        fontSize: 12.sp,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedStatus = status);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoadingRiwayat.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.errorMessage.isNotEmpty) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          controller.errorMessage.value,
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 12.h),
                        ElevatedButton(
                          onPressed: controller.loadRiwayat,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final filtered = _selectedStatus == 'Semua'
                  ? controller.riwayatList
                  : controller.riwayatList
                      .where(
                        (e) =>
                            e.status.toLowerCase() ==
                            _selectedStatus.toLowerCase(),
                      )
                      .toList();

              if (filtered.isEmpty) {
                return RefreshIndicator(
                  onRefresh: controller.loadRiwayat,
                  child: ListView(
                    children: [
                      SizedBox(height: 120.h),
                      Center(
                        child: Text(
                          'Belum ada riwayat laporan.',
                          style: TextStyle(
                            color: TextColors.grey500,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.loadRiwayat,
                child: ListView.separated(
                  padding: EdgeInsets.all(16.w),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => SizedBox(height: 12.h),
                  itemBuilder: (context, index) {
                    return _buildReportCard(filtered[index]);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildReportCard(TanahPekaranganReport report) {
    final dateStr = DateFormat('dd-MM-yyyy HH:mm').format(report.createdAt);
    final hasCatatan =
        report.catatan != null && report.catatan!.trim().isNotEmpty;

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TypographyStyles.bodyCaptionSemiBold(
                'Laporan #${report.id}',
                color: TextColors.grey700,
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: _statusBgColor(report.status),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  report.status,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    color: _statusTextColor(report.status),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            dateStr,
            style: TextStyle(fontSize: 11.sp, color: TextColors.grey500),
          ),
          if (hasCatatan) ...[
            SizedBox(height: 10.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.comment_outlined,
                    size: 16.sp,
                    color: Colors.red.shade700,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      'Catatan Admin: ${report.catatan}',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.red.shade800,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: 10.h),
          const Divider(height: 1),
          SizedBox(height: 8.h),
          ...report.items.asMap().entries.map((entry) {
            final idx = entry.key + 1;
            final item = entry.value;
            return Padding(
              padding: EdgeInsets.only(bottom: 6.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$idx. ',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: TextColors.grey600,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${item.kategori} • ${item.komoditi} (Jumlah: ${item.jumlah})',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: TextColors.grey700,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
