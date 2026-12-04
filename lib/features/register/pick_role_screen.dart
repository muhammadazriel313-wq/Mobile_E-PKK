import 'package:epkk_nganjuk/common/colors.dart';
import 'package:epkk_nganjuk/common/typography.dart';
import 'package:epkk_nganjuk/features/akun/panduan/admin_contact_helper.dart';
import 'package:epkk_nganjuk/features/auth/auth_controller.dart';
import 'package:epkk_nganjuk/features/auth/button/button_file.dart';
import 'package:epkk_nganjuk/features/auth/component/drop_down.dart';
import 'package:epkk_nganjuk/features/auth/component/header_text.dart';
import 'package:epkk_nganjuk/features/auth/component/icon_button_back.dart';
import 'package:epkk_nganjuk/features/register/pick_role_controller.dart';
import 'package:epkk_nganjuk/features/register/role/dropdown_model.dart';
import 'package:epkk_nganjuk/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zoom_tap_animation/zoom_tap_animation.dart';

class PickRoleScreen extends StatelessWidget {
  PickRoleScreen({super.key});

  final PickRoleController pickRoleController = Get.put(PickRoleController());

  final AuthController authController = Get.find<AuthController>();

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments ?? {};

    final role_id = args['role_id'] ?? '';
    final role_name = args['role_name'] ?? '';
    final full_name = args['full_name'] ?? '';
    final phone_number = args['phone_number'] ?? '';
    final password = args['password'] ?? '';
    final foto_file = args['foto_file'];

    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),

          child: Form(
            key: _formKey,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                /// BACK
                IconButtonBack(
                  onTab: () {
                    Get.toNamed(
                      Routes.REGISTER,

                      arguments: {
                        'roleID': role_id,
                        'roleName': role_name,
                        'foto_file': foto_file,
                      },
                    );
                  },
                ),

                SizedBox(height: screenHeight * 0.03),

                /// HEADER
                HeaderText(
                  firstText: 'Pilih Wilayah & Posisi',

                  bodyText:
                      'Anda dapat memasukkan nama kecamatan, nama desa dan role bidang sesuai dengan posisi Anda sekarang.',
                ),

                SizedBox(height: 30.h),

                /// KECAMATAN
                TypographyStyles.bodyCaptionMedium(
                  'Kecamatan',
                  color: TextColors.grey700,
                ),

                SizedBox(height: 14.h),

                DropdownComponent(
                  randomlabel: 'Pilih Kecamatan',

                  errorKosong: 'Harap pilih kecamatan anda',

                  listItem: kecamatanList.map((k) => k.name).toList(),

                  hintText: 'Pilih kecamatan',

                  svgIconPath: 'assets/icons/ic_location.svg',

                  onChanged: (selectedKecamatan) {
                    pickRoleController.updateKecamatan(selectedKecamatan);
                  },
                ),

                SizedBox(height: 20.h),

                /// DESA
                TypographyStyles.bodyCaptionMedium(
                  'Desa',
                  color: TextColors.grey700,
                ),

                SizedBox(height: 14.h),

                Obx(
                  () => DropdownComponent(
                    randomlabel: 'Pilih Desa',

                    errorKosong: 'Harap pilih desa anda',

                    listItem: pickRoleController.desaList,

                    hintText: 'Pilih desa',

                    svgIconPath: 'assets/icons/ic_location.svg',

                    selectedValue:
                        pickRoleController.desaList.contains(
                          pickRoleController.selectedDesa.value,
                        )
                        ? pickRoleController.selectedDesa.value
                        : null,

                    onChanged: (selectedDesa) {
                      pickRoleController.updateDesa(selectedDesa);
                    },
                  ),
                ),

                SizedBox(height: 20.h),

                /// ROLE BIDANG
                TypographyStyles.bodyCaptionMedium(
                  'Role bidang',
                  color: TextColors.grey700,
                ),

                SizedBox(height: 14.h),

                DropdownComponent(
                  maxHeight: 200.h,

                  randomlabel: 'Pilih Role',

                  errorKosong: 'Harap pilih role anda',

                  listItem: pickRoleController.roleBidang,

                  hintText: 'Pilih role bidang',

                  svgIconPath: 'assets/icons/ic_user_tag.svg',

                  onChanged: (selectedRole) {
                    pickRoleController.updateSelectedRole(selectedRole);
                  },
                ),

                SizedBox(height: 40.h),

                /// BUTTON
                ZoomTapAnimation(
                  child: Obx(() {
                    final isBusy =
                        authController.isCheckingRegion.value ||
                        authController.isAuthRegister.value;
                    final buttonText = authController.isCheckingRegion.value
                        ? 'Memeriksa Wilayah...'
                        : (authController.isAuthRegister.value
                              ? 'Mendaftarkan Akun...'
                              : 'Daftar');

                    return ButtonFill(
                      text: buttonText,
                      textColor: Colors.white,
                      isLoading: isBusy,

                      onPressed: isBusy
                          ? null
                          : () async {
                              if (_formKey.currentState!.validate()) {
                                final subdistrict =
                                    pickRoleController.kecamatanSelected.value;
                                final village =
                                    pickRoleController.selectedDesa.value;

                                // Cek batasan 1 akun per wilayah sebelum langsung mendaftar
                                final regionResult = await authController
                                    .checkRegionAvailability(
                                      roleId: role_id,
                                      subdistrict: subdistrict,
                                      village: village,
                                      phoneNumber: phone_number,
                                    );

                                if (regionResult.status !=
                                    RegionCheckStatus.available) {
                                  if (!context.mounted) return;
                                  _showRegistrationIssueDialog(
                                    context: context,
                                    status: regionResult.status,
                                    message: regionResult.message,
                                    roleName: role_name,
                                    subdistrict: subdistrict,
                                    village: village,
                                    fullName: full_name,
                                    phoneNumber: phone_number,
                                  );
                                  return;
                                }

                                // Langsung daftar tanpa kode OTP
                                final registered = await authController
                                    .authRegisterController(
                                      full_name: full_name,
                                      phone_number: phone_number,
                                      id_subdistrict: subdistrict,
                                      id_village: village,
                                      role_id: role_id,
                                      id_organization: pickRoleController
                                          .selectedRoleBidangID
                                          .value
                                          .toString(),
                                      password: password,
                                      kode_otp: '',
                                      foto: foto_file is XFile
                                          ? foto_file
                                          : null,
                                      showErrorSnackbar: false,
                                    );

                                if (!registered && context.mounted) {
                                  _showRegistrationIssueDialog(
                                    context: context,
                                    status:
                                        authController.lastRegisterStatus.value,
                                    message: authController.errorMessage.value,
                                    roleName: role_name,
                                    subdistrict: subdistrict,
                                    village: village,
                                    fullName: full_name,
                                    phoneNumber: phone_number,
                                  );
                                }
                              }
                            },
                    );
                  }),
                ),

                SizedBox(height: 25.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showRegistrationIssueDialog({
    required BuildContext context,
    required RegionCheckStatus status,
    required String message,
    required String roleName,
    required String subdistrict,
    required String village,
    required String fullName,
    required String phoneNumber,
  }) {
    late final String title;
    late final IconData icon;
    late final Color iconColor;
    final bool isRegionExists = status == RegionCheckStatus.regionExists;

    switch (status) {
      case RegionCheckStatus.regionExists:
        title = 'Wilayah Sudah Terdaftar';
        icon = Icons.warning_amber_rounded;
        iconColor = Colors.red.shade600;
        break;
      case RegionCheckStatus.networkError:
        title = 'Gangguan Jaringan';
        icon = Icons.wifi_off_rounded;
        iconColor = Colors.orange.shade700;
        break;
      case RegionCheckStatus.phoneExists:
        title = 'Nomor Sudah Terdaftar';
        icon = Icons.phone_disabled_rounded;
        iconColor = Colors.red.shade600;
        break;
      case RegionCheckStatus.serverError:
      case RegionCheckStatus.available:
        title = 'Pendaftaran Gagal';
        icon = Icons.error_outline_rounded;
        iconColor = Colors.red.shade600;
        break;
    }

    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(icon, color: iconColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
        content: Text.rich(
          TextSpan(
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              height: 1.4,
            ),
            children: [
              TextSpan(
                text: isRegionExists ? '${message.trim()} ' : message,
              ),
              if (isRegionExists)
                WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: GestureDetector(
                    onTap: () async {
                      Get.back();
                      await AdminContactHelper.wilayahSudahTerdaftarWhatsApp(
                        context,
                        roleName: roleName,
                        subdistrict: subdistrict,
                        village: village,
                        fullName: fullName,
                        phoneNumber: phoneNumber,
                      );
                    },
                    child: const Text(
                      'Hubungi admin',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF0066CC),
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                        decorationColor: Color(0xFF0066CC),
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              isRegionExists ? 'Tutup' : 'Mengerti',
              style: TextStyle(
                color: isRegionExists
                    ? Colors.grey.shade700
                    : const Color(0xFF3F8FC1),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
