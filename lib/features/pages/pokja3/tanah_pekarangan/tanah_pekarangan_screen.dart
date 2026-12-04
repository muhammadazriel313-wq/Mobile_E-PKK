import 'package:epkk_nganjuk/common/appbar/custom_appbar.dart';
import 'package:epkk_nganjuk/common/colors.dart';
import 'package:epkk_nganjuk/common/typography.dart';
import 'package:epkk_nganjuk/features/auth/button/button_file.dart';
import 'package:epkk_nganjuk/features/home/nav_controller.dart';
import 'package:epkk_nganjuk/features/pages/pokja3/tanah_pekarangan/tanah_pekarangan_controller.dart';
import 'package:epkk_nganjuk/features/pages/pokja3/tanah_pekarangan/tanah_pekarangan_model.dart';
import 'package:epkk_nganjuk/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:zoom_tap_animation/zoom_tap_animation.dart';

class _TanahPekaranganRowControllers {
  final TextEditingController kategori = TextEditingController();
  final TextEditingController komoditi = TextEditingController();
  final TextEditingController jumlah = TextEditingController();

  void dispose() {
    kategori.dispose();
    komoditi.dispose();
    jumlah.dispose();
  }
}

class TanahPekaranganScreen extends StatefulWidget {
  const TanahPekaranganScreen({super.key});

  @override
  State<TanahPekaranganScreen> createState() => _TanahPekaranganScreenState();
}

class _TanahPekaranganScreenState extends State<TanahPekaranganScreen> {
  final _formKey = GlobalKey<FormState>();
  final TanahPekaranganController controller =
      Get.put(TanahPekaranganController());
  final List<_TanahPekaranganRowControllers> _rows = [
    _TanahPekaranganRowControllers(),
  ];

  @override
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  void _addRow() {
    setState(() {
      _rows.add(_TanahPekaranganRowControllers());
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
        ..add(_TanahPekaranganRowControllers());
    });
  }

  Widget _buildInputField({
    required TextEditingController textController,
    required String label,
    required String hintText,
    required String? Function(String?) validator,
    int maxLength = 100,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    TextInputAction action = TextInputAction.next,
  }) {
    return TextFormField(
      controller: textController,
      textInputAction: action,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLength: maxLength,
      style: TextStyle(
        fontSize: 14.sp,
        fontFamily: 'DMSans',
        color: const Color(0xFF111827),
        fontWeight: FontWeight.w500,
      ),
      validator: validator,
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
        title: 'Tanah Pekarangan / AKU HATINYA PKK',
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
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(color: const Color(0xFFBBF7D0)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: const Color(0xFF16A34A),
                              size: 20.sp,
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: TypographyStyles.bodyCaptionSmallReguler(
                                'Anda dapat menambahkan lebih dari 1 baris item dalam satu laporan menggunakan tombol "+ Tambah Baris".',
                                color: const Color(0xFF166534),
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
                                _buildInputField(
                                  textController: row.kategori,
                                  label: 'Kategori',
                                  hintText:
                                      'contoh: peternakan, perikanan, warung hidup, toga, tanaman keras, lainnya',
                                  maxLength: 100,
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Kategori wajib diisi'
                                          : null,
                                ),
                                SizedBox(height: 14.h),
                                _buildInputField(
                                  textController: row.komoditi,
                                  label: 'Komoditi',
                                  hintText: 'contoh: Lele, Ayam, Jahe',
                                  maxLength: 255,
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Komoditi wajib diisi'
                                          : null,
                                ),
                                SizedBox(height: 14.h),
                                _buildInputField(
                                  textController: row.jumlah,
                                  label: 'Jumlah',
                                  hintText: 'contoh: 10 (angka minimal 0)',
                                  maxLength: 10,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  action: index == _rows.length - 1
                                      ? TextInputAction.done
                                      : TextInputAction.next,
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return 'Jumlah wajib diisi';
                                    }
                                    final parsed = int.tryParse(v.trim());
                                    if (parsed == null || parsed < 0) {
                                      return 'Jumlah harus angka minimal 0';
                                    }
                                    return null;
                                  },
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
                                          (r) => TanahPekaranganItem(
                                            kategori: r.kategori.text.trim(),
                                            komoditi: r.komoditi.text.trim(),
                                            jumlah: int.parse(
                                              r.jumlah.text.trim(),
                                            ),
                                          ),
                                        )
                                        .toList();

                                    final ok = await controller
                                        .submitTanahPekarangan(items: items);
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
