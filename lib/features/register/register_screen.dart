import 'dart:typed_data';

import 'package:epkk_nganjuk/common/colors.dart';
import 'package:epkk_nganjuk/common/typography.dart';
import 'package:epkk_nganjuk/core/ambil_foto.dart';
import 'package:epkk_nganjuk/features/auth/auth_controller.dart';
import 'package:epkk_nganjuk/features/auth/button/button_file.dart';
import 'package:epkk_nganjuk/features/auth/component/footer_text.dart';
import 'package:epkk_nganjuk/features/auth/component/header_text.dart';
import 'package:epkk_nganjuk/features/auth/component/icon_button_back.dart';
import 'package:epkk_nganjuk/features/auth/component/input_form.dart';
import 'package:epkk_nganjuk/features/auth/component/input_password.dart';
import 'package:epkk_nganjuk/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zoom_tap_animation/zoom_tap_animation.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _nomorController = TextEditingController();
  final _passController = TextEditingController();
  final _konfirmPassController = TextEditingController();

  final AuthController authController = Get.find<AuthController>();

  late String roleId;
  late String roleName;

  XFile? _fotoProfil;
  Uint8List? _fotoBytes;
  String? _fotoError;

  @override
  void initState() {
    super.initState();

    final args = Get.arguments ?? {};

    roleId = args['roleID'] ?? '';
    roleName = args['roleName'] ?? '';

    final fotoSebelumnya = args['foto_file'];
    if (fotoSebelumnya is XFile) {
      _fotoProfil = fotoSebelumnya;
      fotoSebelumnya.readAsBytes().then((bytes) {
        if (mounted) {
          setState(() {
            _fotoBytes = bytes;
          });
        }
      });
    }
  }

  void _pilihSumberFoto() {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18.r),
        ),
        title: Text(
          'Foto Profil',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.camera_alt_rounded,
                color: BrandColors.brandPrimary500,
              ),
              title: Text(
                'Kamera',
                style: TextStyle(fontSize: 14.sp, color: Colors.black87),
              ),
              onTap: () {
                Get.back();
                _ambilFoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library_rounded,
                color: BrandColors.brandPrimary500,
              ),
              title: Text(
                'Galeri',
                style: TextStyle(fontSize: 14.sp, color: Colors.black87),
              ),
              onTap: () {
                Get.back();
                _ambilFoto(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _ambilFoto(ImageSource source) async {
    try {
      final picked = await AmbilFoto.pilih(
        source,
        imageQuality: 70,
        maxWidth: 800,
      );

      if (picked == null) return;

      final bytes = await picked.readAsBytes();

      if (!mounted) return;

      setState(() {
        _fotoProfil = picked;
        _fotoBytes = bytes;
        _fotoError = null;
      });
    } catch (e) {
      debugPrint('Gagal memilih foto: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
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
                      Routes.AUTH_LOGIN,

                      arguments: {'roleID': roleId, 'roleName': roleName},
                    );
                  },
                ),

                SizedBox(height: screenHeight * 0.03),

                /// HEADER
                HeaderText(
                  firstText: 'Daftar sebagai $roleName',

                  bodyText:
                      'Daftar sebagai $roleName merupakan pengguna Anggota PKK yang berasal dari Desa. Silahkan isikan form yang sudah disediakan untuk mendaftarkan akun anda',
                ),

                SizedBox(height: screenHeight * 0.04),

                /// FOTO PROFIL (WAJIB)
                Center(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: _pilihSumberFoto,
                        child: Container(
                          width: 96.r,
                          height: 96.r,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: BrandColors.brandPrimary50,
                            border: Border.all(
                              color: _fotoError == null
                                  ? BrandColors.brandPrimary200
                                  : Colors.red,
                              width: 2,
                            ),
                          ),
                          child: ClipOval(
                            child: _fotoBytes != null
                                ? Image.memory(
                                    _fotoBytes!,
                                    fit: BoxFit.cover,
                                    width: 96.r,
                                    height: 96.r,
                                  )
                                : Icon(
                                    Icons.person,
                                    size: 42.sp,
                                    color: BrandColors.brandPrimary500,
                                  ),
                          ),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        _fotoBytes == null
                            ? 'Foto profil (wajib)'
                            : 'Ganti foto profil',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: BrandColors.brandPrimary500,
                        ),
                      ),
                      if (_fotoError != null) ...[
                        SizedBox(height: 4.h),
                        Text(
                          _fotoError!,
                          style: TextStyle(fontSize: 11.sp, color: Colors.red),
                        ),
                      ],
                    ],
                  ),
                ),

                SizedBox(height: 20.h),

                /// NAMA
                TypographyStyles.bodyCaptionMedium(
                  'Nama',
                  color: TextColors.grey700,
                ),

                SizedBox(height: 14.h),

                InputForm(
                  controller: _nameController,
                  hintText: 'Ahmad ...',
                  svgIconPath: 'assets/icons/ic_profile.svg',

                  inputFormatters: [],

                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Masukkan nama anda';
                    }

                    return null;
                  },
                ),

                SizedBox(height: 20.h),

                /// NOMOR
                TypographyStyles.bodyCaptionMedium(
                  'Nomor WhatsApp',
                  color: TextColors.grey700,
                ),

                SizedBox(height: 14.h),

                InputForm(
                  controller: _nomorController,
                  hintText: '0821xxxx',
                  svgIconPath: 'assets/icons/ic_call.svg',

                  keyboardType: TextInputType.phone,

                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Masukkan nomor whatsapp anda';
                    }

                    return null;
                  },
                ),

                SizedBox(height: 20.h),

                /// PASSWORD
                TypographyStyles.bodyCaptionMedium(
                  'Password',
                  color: TextColors.grey700,
                ),

                SizedBox(height: 14.h),

                InputPassword(
                  controller: _passController,
                  hintText: '••••••••••',
                  svgIconPath: 'assets/icons/ic_lock.svg',

                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Masukkan password anda';
                    }
                    if (value.length < 8) {
                      return 'Password minimal 8 karakter';
                    }

                    return null;
                  },
                ),

                SizedBox(height: 20.h),

                /// KONFIRM PASSWORD
                TypographyStyles.bodyCaptionMedium(
                  'Konfirmasi password',
                  color: TextColors.grey700,
                ),

                SizedBox(height: 14.h),

                InputPassword(
                  controller: _konfirmPassController,

                  hintText: '••••••••••',

                  svgIconPath: 'assets/icons/ic_lock.svg',

                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Masukkan konfirmasi password anda';
                    }

                    return null;
                  },
                ),

                SizedBox(height: 35.h),

                /// BUTTON
                ZoomTapAnimation(
                  child: Obx(
                    () => ButtonFill(
                      text: "Lanjut",
                      textColor: Colors.white,

                      isLoading: authController.isAuthLogin.value,

                      onPressed: authController.isAuthLogin.value
                          ? null
                          : () {
                              if (_formKey.currentState!.validate()) {
                                if (_fotoProfil == null) {
                                  setState(() {
                                    _fotoError =
                                        'Harap unggah foto profil anda';
                                  });

                                  return;
                                }

                                if (_passController.text !=
                                    _konfirmPassController.text) {
                                  Get.snackbar(
                                    'Error',

                                    'Password dan konfirmasi password tidak cocok',

                                    snackPosition: SnackPosition.TOP,

                                    backgroundColor: Colors.red,

                                    colorText: Colors.white,
                                  );

                                  return;
                                }

                                Get.toNamed(
                                  Routes.PICK_ROLE,

                                  arguments: {
                                    'role_id': roleId,

                                    'role_name': roleName,

                                    'full_name': _nameController.text,

                                    'phone_number': _nomorController.text,

                                    'password': _passController.text,

                                    'foto_file': _fotoProfil,
                                  },
                                );
                              }
                            },
                    ),
                  ),
                ),

                SizedBox(height: 20.h),

                /// FOOTER
                Center(
                  child: FooterText(
                    firstText: 'Sudah punya akun?',

                    secondText: 'Masuk',

                    onTab: () {
                      Get.toNamed(
                        Routes.AUTH_LOGIN,

                        arguments: {'roleID': roleId, 'roleName': roleName},
                      );
                    },
                  ),
                ),

                SizedBox(height: 20.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
