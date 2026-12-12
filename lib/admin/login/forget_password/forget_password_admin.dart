import 'package:fashion_business_app/admin/login/login_admin_screen.dart';
import 'package:fashion_business_app/admin/web/theme/admin_theme.dart';
import 'package:fashion_business_app/features/authentication/controllers/forget_password/forget_passwrod_controller.dart';
import 'package:fashion_business_app/utils/validators/validation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class ForgetPasswordAdmin extends StatelessWidget {
  const ForgetPasswordAdmin({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ForgetPasswordController>()
        ? ForgetPasswordController.instance
        : Get.put(ForgetPasswordController());

    return Theme(
      data: AdminTheme.light,
      child: Scaffold(
        backgroundColor: AdminColors.canvas,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: AdminColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AdminColors.border),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0A0F172A),
                        blurRadius: 24,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextButton.icon(
                        onPressed: () => Get.offAll(() => const LoginAdminScreen()),
                        style: TextButton.styleFrom(
                          foregroundColor: AdminColors.inkSecondary,
                          backgroundColor: Colors.transparent,
                          side: BorderSide.none,
                          minimumSize: Size.zero,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.arrow_back_rounded, size: 16),
                        label: const AdminText(
                          'Quay lại đăng nhập',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AdminColors.sageSoft,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Iconsax.key,
                          size: 20,
                          color: AdminColors.forest,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const AdminText(
                        'Khôi phục mật khẩu quản trị',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: AdminColors.ink,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const AdminText(
                        'Nhập địa chỉ email quản trị viên để nhận liên kết đặt lại mật khẩu.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AdminColors.inkSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Form(
                        key: controller.forgetPasswordFormKey,
                        child: TextFormField(
                          controller: controller.email,
                          validator: TValidator.validateEmail,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => controller.sendPasswordResetEmail(),
                          decoration: adminInputDecoration(
                            label: 'Email quản trị viên',
                            prefixIcon: const Icon(
                              Iconsax.sms,
                              size: 18,
                              color: AdminColors.inkMuted,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: FilledButton(
                          onPressed: () => controller.sendPasswordResetEmail(),
                          style: FilledButton.styleFrom(
                            backgroundColor: AdminColors.forest,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const AdminText(
                            'Gửi email khôi phục',
                            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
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
