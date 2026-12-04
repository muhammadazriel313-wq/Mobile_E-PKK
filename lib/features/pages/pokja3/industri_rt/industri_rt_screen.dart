import 'package:epkk_nganjuk/common/appbar/custom_appbar.dart';
import 'package:epkk_nganjuk/common/colors.dart';
import 'package:epkk_nganjuk/common/typography.dart';
import 'package:epkk_nganjuk/features/auth/button/button_file.dart';
import 'package:epkk_nganjuk/features/home/nav_controller.dart';
import 'package:epkk_nganjuk/features/pages/pokja3/industri_rt/industri_rt_controller.dart';
import 'package:epkk_nganjuk/features/pages/pokja3/industri_rt/industri_rt_model.dart';
import 'package:epkk_nganjuk/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:zoom_tap_animation/zoom_tap_animation.dart';

class _IndustriRtRowControllers {
  final TextEditingController kategori = TextEditingController();
  final TextEditingController komoditi = TextEditingController();
  final TextEditingController volume = TextEditingController();

  void dispose() {
    kategori.dispose();
    komoditi.dispose();
    volume.dispose();
  }
}

class IndustriRtScreen extends StatefulWidget {
  const IndustriRtScreen({super.key});

  @override
  State<IndustriRtScreen> createState() => _IndustriRtScreenState();
}

class _IndustriRtScreenState extends State<IndustriRtScreen> {
  final _formKey = GlobalKey<FormState>();
  final IndustriRtController controller = Get.put(IndustriRtController());
  final List<_IndustriRtRowControllers> _rows = [_IndustriRtRowControllers()];

  @override
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  void _addRow() {
    setState(() {
      _rows.add(_IndustriRtRowControllers());
    });
  }

  void _removeRow(int index) {
    if (_rows.length <= 1) return;
    setState(() {
      final removed = _rows.removeAt(index);
      removed.dispose();
    });
  }

  void _resetRows() {
    setState(() {
      for (final row in _rows) {
        row.dispose();
      }
      _rows
        ..clear()
        ..add(_IndustriRtRowControllers());
    });
  }

  Widget _buildTextField({
    required TextEditingController textController,
    required String label,
    required String hintText,
    required String emptyError,
    int maxLength = 100,
    TextInputAction action = TextInputAction.next,
  }) {
    return TextFormField(
      controller: textController,
      textInputAction: action,
      maxLength: maxLength,
      style: TextStyle(
        fontSize: 14.sp,
        fontFamily: 'DMSans',
        color: const Color(0xFF111827),
        fontWeight: FontWeight.w500,
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return emptyError;
        }
        return null;
      },
      decoration: InputDecoration(
        counterText: '',
        labelText: label,
        hintText: hintText,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: TextStyle(
          fontSize: 13.sp,
          fontFamily: 'DMSans',
          color: TextColors.grey600,
          fontWeight: FontWeight.w500,
        ),
        hintStyle: TextStyle(
          fontSize: 13.sp,
          fontFamily: 'DMSans',
          color: TextColors.grey400,
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: TextColors.grey300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: TextColors.grey300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: const BorderSide(color: Color(0xFF3F8FC1), width: 1.5),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final isTablet = media.size.width >= 600;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      appBar: AppBarPrimary(
        title: 'Kategori Industri Rumah Tangga',
        onBack: () => Get.back(),
        actionWidget: IconButton(
          tooltip: 'Riwayat Laporan',
          icon: Icon(
            Icons.history_rounded,
            color: const Color(0xFF3F8FC1),
            size: 24.sp,
          ),
          onPressed: () {
            if (Get.isRegistered<NavController>()) {
              Get.find<NavController>().changeTabIndex(1);
            }
            Get.offAllNamed(Routes.MAIN);
          },
        ),
      ),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(
              left: isTablet ? 40.w : 16.w,
              right: isTablet ? 40.w : 16.w,
              top: 16.h,
              bottom: media.viewInsets.bottom + 24.h,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isTablet ? 650 : double.infinity,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0F7FF),
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: const Color(0xFF2563EB),
                              size: 20.sp,
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: TypographyStyles.bodyCaptionSmallReguler(
                                'Anda dapat menambahkan lebih dari 1 baris item dalam satu laporan menggunakan tombol "+ Tambah Baris".',
                                color: const Color(0xFF1E40AF),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _rows.length,
                        separatorBuilder: (_, _) => SizedBox(height: 14.h),
                        itemBuilder: (context, index) {
                          final row = _rows[index];
                          return Container(
                            padding: EdgeInsets.all(14.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    TypographyStyles.bodyCaptionSemiBold(
                                      'Item #${index + 1}',
                                      color: TextColors.grey700,
                                    ),
                                    if (_rows.length > 1)
                                      TextButton.icon(
                                        onPressed: () => _removeRow(index),
                                        style: TextButton.styleFrom(
                                          foregroundColor: Colors.red.shade600,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8.w,
                                            vertical: 4.h,
                                          ),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        icon: Icon(
                                          Icons.delete_outline_rounded,
                                          size: 18.sp,
                                        ),
                                        label: Text(
                                          'Hapus',
                                          style: TextStyle(fontSize: 12.sp),
                                        ),
                                      ),
                                  ],
                                ),
                                SizedBox(height: 14.h),
                                _buildTextField(
                                  textController: row.kategori,
                                  label: 'Kategori',
                                  hintText:
                                      'contoh: pangan, sandang, konveksi, jasa, lain-lain',
                                  emptyError: 'Kategori wajib diisi',
                                  maxLength: 100,
                                ),
                                SizedBox(height: 14.h),
                                _buildTextField(
                                  textController: row.komoditi,
                                  label: 'Komoditi',
                                  hintText: 'contoh: Keripik Singkong, Batik',
                                  emptyError: 'Komoditi wajib diisi',
                                  maxLength: 255,
                                ),
                                SizedBox(height: 14.h),
                                _buildTextField(
                                  textController: row.volume,
                                  label: 'Volume',
                                  hintText: 'contoh: 50 atau 50 kg',
                                  emptyError: 'Volume wajib diisi',
                                  maxLength: 100,
                                  action: index == _rows.length - 1
                                      ? TextInputAction.done
                                      : TextInputAction.next,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 14.h),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _addRow,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('+ Tambah Baris'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF3F8FC1),
                            side: const BorderSide(color: Color(0xFF3F8FC1)),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 20.h),
                      ZoomTapAnimation(
                        child: Obx(
                          () => ButtonFill(
                            text: controller.isSubmitting.value
                                ? 'Mengirim...'
                                : 'Kirim Laporan',
                            textColor: Colors.white,
                            onPressed: controller.isSubmitting.value
                                ? null
                                : () async {
                                    if (!(_formKey.currentState?.validate() ??
                                        false)) {
                                      return;
                                    }

                                    final items = _rows
                                        .map(
                                          (r) => IndustriRtItem(
                                            kategori: r.kategori.text.trim(),
                                            komoditi: r.komoditi.text.trim(),
                                            volume: r.volume.text.trim(),
                                          ),
                                        )
                                        .toList();

                                    final ok = await controller.submitIndustriRt(
                                      items: items,
                                    );
                                    if (ok && mounted) {
                                      _formKey.currentState?.reset();
                                      _resetRows();
                                      if (Get.isRegistered<NavController>()) {
                                        Get.find<NavController>()
                                            .changeTabIndex(1);
                                      }
                                      Get.offAllNamed(Routes.MAIN);
                                    }
                                  },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
