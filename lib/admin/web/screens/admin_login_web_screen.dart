import 'package:fashion_business_app/admin/web/theme/admin_theme.dart';
import 'package:fashion_business_app/data/repositories/authentication/authentication_repository.dart';
import 'package:fashion_business_app/features/authentication/screens/login/login.dart';
import 'package:fashion_business_app/utils/constants/admin_config.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:iconsax/iconsax.dart';

class AdminLoginWebScreen extends StatefulWidget {
  const AdminLoginWebScreen({super.key});

  @override
  State<AdminLoginWebScreen> createState() => _AdminLoginWebScreenState();
}

class _AdminLoginWebScreenState extends State<AdminLoginWebScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _storage = GetStorage();

  bool _obscurePassword = true;
  bool _rememberEmail = true;
  bool _submitting = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final savedEmail = _storage.read<String>('ADMIN_REMEMBER_EMAIL');
    if (savedEmail != null &&
        savedEmail.isNotEmpty &&
        AdminConfig.isAdminEmail(savedEmail)) {
      _emailController.text = savedEmail;
    } else {
      if (savedEmail != null) {
        _storage.remove('ADMIN_REMEMBER_EMAIL');
      }
      _emailController.text = AdminConfig.adminEmail;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (!AdminConfig.isAdminEmail(email)) {
      setState(() {
        _errorText =
            'Email này là tài khoản khách hàng. Chỉ quản trị viên (${AdminConfig.adminEmail}) mới được phép truy cập.';
      });
      return;
    }

    setState(() {
      _submitting = true;
      _errorText = null;
    });

    try {
      if (_rememberEmail) {
        await _storage.write('ADMIN_REMEMBER_EMAIL', email);
      } else {
        await _storage.remove('ADMIN_REMEMBER_EMAIL');
      }
      await AuthenticationRepository.instance
          .loginWithEmailAndPassword(email, password);
      AuthenticationRepository.instance.screenRedirectAdmin();
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorText = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Future<void> _showResetPasswordDialog() async {
    final resetEmail = TextEditingController(text: AdminConfig.adminEmail);
    final sent = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => Theme(
        data: AdminTheme.light,
        child: Dialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AdminColors.border),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SizedBox(
              width: 420,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(height: 4, color: AdminColors.forest),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 18, 18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AdminColors.forest,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: const Icon(
                                Iconsax.key,
                                size: 19,
                                color: AdminColors.sage,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: AdminText(
                                'Khôi phục mật khẩu quản trị',
                                style: TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w700,
                                  color: AdminColors.ink,
                                ),
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: () =>
                                  Navigator.of(dialogCtx).pop(false),
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 19,
                                color: AdminColors.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const AdminText(
                          'Hệ thống sẽ gửi liên kết đặt lại mật khẩu về email quản trị viên đã đăng ký trên Firebase Auth.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AdminColors.inkSecondary,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: resetEmail,
                          readOnly: true,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AdminColors.ink,
                          ),
                          decoration: adminInputDecoration(
                            label: 'Email quản trị viên',
                            prefixIcon: const Icon(
                              Iconsax.sms,
                              size: 18,
                              color: AdminColors.forest,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 13,
                    ),
                    decoration: const BoxDecoration(
                      color: AdminColors.surfaceMuted,
                      border: Border(
                        top: BorderSide(color: AdminColors.border),
                      ),
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        OutlinedButton(
                          onPressed: () => Navigator.of(dialogCtx).pop(false),
                          child: const AdminText('Đóng'),
                        ),
                        FilledButton.icon(
                          onPressed: () async {
                            try {
                              await AuthenticationRepository.instance
                                  .sendPasswordResetEmail(
                                resetEmail.text.trim(),
                              );
                              if (dialogCtx.mounted) {
                                Navigator.of(dialogCtx).pop(true);
                              }
                            } catch (e) {
                              if (dialogCtx.mounted) {
                                ScaffoldMessenger.of(dialogCtx).showSnackBar(
                                  SnackBar(
                                    content: AdminText(
                                      'Không gửi được email: $e',
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                          icon: const Icon(Iconsax.send_2, size: 15),
                          label: const AdminText('Gửi email khôi phục'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ),
          ),
        ),
      ),
    );
    resetEmail.dispose();
    if (sent == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: AdminText(
            'Đã gửi liên kết đặt lại mật khẩu tới email quản trị viên.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 940;

    return Theme(
      data: AdminTheme.light,
      child: Scaffold(
        backgroundColor: AdminColors.canvas,
        body: isDesktop
            ? Row(
                children: [
                  const Expanded(flex: 11, child: _AdminLoginShowcasePanel()),
                  Expanded(
                    flex: 10,
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(40),
                        child: _buildLoginCard(),
                      ),
                    ),
                  ),
                ],
              )
            : SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const _MobileBrandHeader(),
                        const SizedBox(height: 22),
                        _buildLoginCard(),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildLoginCard() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 432),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AdminColors.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F0F172A),
              blurRadius: 28,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 4, color: AdminColors.forest),
            Padding(
              padding: const EdgeInsets.all(32),
              child: Form(
                key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    const AdminBadge(
                      label: 'ADMIN WEB PORTAL',
                      color: AdminColors.forest,
                      bgColor: AdminColors.sageSoft,
                      icon: Iconsax.shield_tick,
                    ),
                    if (!kIsWeb)
                      TextButton.icon(
                        onPressed: () => Get.offAll(() => const LoginScreen()),
                        icon: const Icon(Icons.arrow_back_rounded, size: 15),
                        label: const AdminText(
                          'App khách',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const AdminText(
                'Đăng nhập quản trị',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                  color: AdminColors.ink,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              const AdminText(
                'Quản lý sản phẩm, đơn hàng, thương hiệu, danh mục, banner, đánh giá và thông báo cửa hàng VELORA.',
                style: TextStyle(
                  fontSize: 13,
                  color: AdminColors.inkSecondary,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 24),
              if (_errorText != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    color: AdminColors.roseBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AdminColors.rose.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Iconsax.warning_2,
                        size: 17,
                        color: AdminColors.rose,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AdminText(
                          _errorText!,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AdminColors.rose,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return adminTr('Vui lòng nhập email quản trị');
                  }
                  if (!v.contains('@')) return adminTr('Email không hợp lệ');
                  return null;
                },
                decoration: adminInputDecoration(
                  label: 'Email quản trị viên',
                  hint: AdminConfig.adminEmail,
                  prefixIcon: const Icon(
                    Iconsax.sms,
                    size: 18,
                    color: AdminColors.inkMuted,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return adminTr('Vui lòng nhập mật khẩu');
                  }
                  return null;
                },
                decoration: adminInputDecoration(
                  label: 'Mật khẩu',
                  hint: 'Nhập mật khẩu quản trị',
                  prefixIcon: const Icon(
                    Iconsax.lock,
                    size: 18,
                    color: AdminColors.inkMuted,
                  ),
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    icon: Icon(
                      _obscurePassword ? Iconsax.eye_slash : Iconsax.eye,
                      size: 18,
                      color: AdminColors.inkMuted,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () =>
                          setState(() => _rememberEmail = !_rememberEmail),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: Checkbox(
                                value: _rememberEmail,
                                activeColor: AdminColors.forest,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                onChanged: (v) =>
                                    setState(() => _rememberEmail = v ?? true),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const AdminText(
                              'Ghi nhớ email',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AdminColors.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _showResetPasswordDialog,
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: AdminColors.forest,
                        side: BorderSide.none,
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const AdminText(
                        'Quên mật khẩu?',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AdminColors.forest,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.forest,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _submitting
                      ? const SizedBox(
                          width: 19,
                          height: 19,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : const AdminText(
                          'Đăng nhập bảng điều khiển',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AdminColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AdminColors.border),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Iconsax.security_user,
                      size: 16,
                      color: AdminColors.forest,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: AdminText(
                        'Chỉ email ${AdminConfig.adminEmail} có quyền Quản trị viên. Các email khác thuộc tài khoản Khách hàng.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AdminColors.inkSecondary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminLoginShowcasePanel extends StatelessWidget {
  const _AdminLoginShowcasePanel();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 0, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/banners/login-velora-concept.png',
              fit: BoxFit.cover,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x8C0B1713),
                    Color(0x4D0B1713),
                    Color(0xEB0B1713),
                  ],
                  stops: [0.0, 0.36, 0.86],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xCC11201B),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0x33DDEABB),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AdminColors.sage.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AdminColors.sage.withValues(alpha: 0.32),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: const AdminText(
                            'V',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: AdminColors.sage,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AdminText(
                              'VELORA',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 3.2,
                              ),
                            ),
                            AdminText(
                              'Cổng quản trị cửa hàng',
                              style: TextStyle(
                                color: Color(0xFFB8C9C1),
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  const AdminText(
                    'Toàn bộ cửa hàng\ntrong một giao diện.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 38,
                      fontWeight: FontWeight.w700,
                      height: 1.16,
                      letterSpacing: -0.9,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const AdminText(
                    'Sản phẩm, đơn hàng và khách hàng. Cùng một trải nghiệm VELORA trên mọi thiết bị.',
                    style: TextStyle(
                      color: Color(0xFFD0DDD6),
                      fontSize: 14.5,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _FeatureChip(
                        icon: Iconsax.box,
                        label: 'Sản phẩm & Biến thể',
                      ),
                      _FeatureChip(
                        icon: Iconsax.shopping_bag,
                        label: 'Đơn hàng & Doanh thu',
                      ),
                      _FeatureChip(
                        icon: Iconsax.award,
                        label: 'Thương hiệu & Danh mục',
                      ),
                      _FeatureChip(
                        icon: Iconsax.gallery,
                        label: 'Banner & Video Lookbook',
                      ),
                      _FeatureChip(
                        icon: Iconsax.star,
                        label: 'Kiểm duyệt Đánh giá',
                      ),
                      _FeatureChip(
                        icon: Iconsax.notification,
                        label: 'Gửi Thông báo',
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const AdminText(
                    'VELORA · Phong cách từng bước chân',
                    style: TextStyle(
                      color: Color(0xFF9FB4AB),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xBF12221D),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0x2EF2F6F3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AdminColors.sage),
          const SizedBox(width: 8),
          AdminText(
            label,
            style: const TextStyle(
              color: Color(0xFFF1F6F3),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileBrandHeader extends StatelessWidget {
  const _MobileBrandHeader();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        AdminText(
          'VELORA',
          style: TextStyle(
            color: AdminColors.ink,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: 4,
          ),
        ),
        SizedBox(height: 6),
        AdminText(
          'Cổng quản trị cửa hàng',
          style: TextStyle(color: AdminColors.inkSecondary, fontSize: 13),
        ),
      ],
    );
  }
}
