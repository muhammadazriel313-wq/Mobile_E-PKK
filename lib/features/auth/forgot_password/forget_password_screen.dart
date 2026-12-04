import 'package:epkk_nganjuk/common/colors.dart';
import 'package:epkk_nganjuk/common/typography.dart';
import 'package:epkk_nganjuk/features/akun/panduan/admin_contact_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../routes/app_routes.dart';
import '../component/header_text.dart';
import '../component/icon_button_back.dart';
import '../component/input_form.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nomorController = TextEditingController();

  late String roleId;
  late String roleName;

  @override
  void initState() {
    super.initState();

    final args = Get.arguments ?? {};

    roleId = args['roleID'] ?? 'ID not found';

    roleName = args['roleName'] ?? 'Tidak diketahui';
  }

  @override
  void dispose() {
    _nomorController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    final isTablet = media.size.width >= 600;

    return Scaffold(
      resizeToAvoidBottomInset: true,

      backgroundColor: Colors.white,

      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),

          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),

                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,

                padding: EdgeInsets.only(
                  left: isTablet ? 40.w : 16.w,

                  right: isTablet ? 40.w : 16.w,

                  top: 16.h,

                  bottom: media.viewInsets.bottom + 30.h,
                ),

                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isTablet ? 500 : double.infinity,
                    ),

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

                                arguments: {
                                  'roleID': roleId,

                                  'roleName': roleName,
                                },
                              );
                            },
                          ),

                          SizedBox(height: 28.h),

                          /// HEADER
                          HeaderText(
                            firstText: 'Lupa Kata Sandi',

                            bodyText:
                                'Silakan hubungi Admin melalui WhatsApp untuk bantuan pengaturan ulang kata sandi akun Anda.',
                          ),

                          SizedBox(height: 28.h),

                          /// IMAGE
                          Center(
                            child: Image.asset(
                              'assets/images/ilustrasi3.png',

                              width: isTablet ? 260.w : 0.60.sw,

                              fit: BoxFit.contain,
                            ),
                          ),

                          SizedBox(height: 32.h),

                          /// LABEL
                          TypographyStyles.bodyCaptionMedium(
                            'Nomor WhatsApp (Opsional)',

                            color: TextColors.grey700,
                          ),

                          SizedBox(height: 14.h),

                          /// INPUT
                          InputForm(
                            controller: _nomorController,

                            hintText: '0821xxxx',

                            svgIconPath: 'assets/icons/ic_call.svg',

                            keyboardType: TextInputType.number,
                          ),

                          SizedBox(height: 32.h),

                          /// LINK HUBUNGI ADMIN
                          Center(
                            child: TextButton(
                              onPressed: () async {
                                await AdminContactHelper.lupaSandiWhatsApp(
                                  context,
                                  phoneNumber: _nomorController.text.trim(),
                                  roleName: roleName,
                                );
                              },
                              child: Text(
                                'Hubungi admin',
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF0066CC),
                                  decoration: TextDecoration.underline,
                                  decorationColor: const Color(0xFF0066CC),
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: 20.h),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
