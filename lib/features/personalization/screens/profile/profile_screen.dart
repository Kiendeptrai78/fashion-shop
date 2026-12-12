import 'package:fashion_business_app/common/widgets/glass/shop_overlays.dart';
import 'package:fashion_business_app/common/widgets/images/circular_image.dart';
import 'package:fashion_business_app/common/widgets/loaders/loader.dart';
import 'package:fashion_business_app/common/widgets/shimmer/shimmer.dart';
import 'package:fashion_business_app/data/repositories/users/user_repository.dart';
import 'package:fashion_business_app/features/personalization/controllers/user_controller.dart';
import 'package:fashion_business_app/utils/constants/image_strings.dart';
import 'package:fashion_business_app/utils/localization/shop_locale.dart';
import 'package:fashion_business_app/utils/validators/validation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'widgets/change_name.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editPhoneNumber(BuildContext context, UserController controller) async {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    var phoneNumber = controller.user.value.phoneNumber;
    final formKey = GlobalKey<FormState>();
    var saving = false;

    await showShopBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEn ? 'Update phone number' : 'Cập nhật số điện thoại',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  isEn
                      ? 'Used for delivery coordination and order support.'
                      : 'Dùng để shipper liên hệ giao hàng và hỗ trợ đổi trả nhanh chóng.',
                  style: TextStyle(fontSize: 12.5, color: Theme.of(ctx).hintColor),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: phoneNumber,
                  onChanged: (value) => phoneNumber = value,
                  keyboardType: TextInputType.phone,
                  autofocus: true,
                  validator: TValidator.validatePhoneNumber,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Iconsax.mobile),
                    labelText: isEn ? 'Phone Number' : 'Số điện thoại',
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF173E32),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: saving
                        ? null
                        : () async {
                            if (!formKey.currentState!.validate()) return;
                            setModalState(() => saving = true);
                            try {
                              final next = phoneNumber.trim();
                              await UserRepository.instance
                                  .updateSingleField({'PhoneNumber': next});
                              controller.user.value.phoneNumber = next;
                              controller.user.refresh();
                              if (ctx.mounted) Navigator.of(ctx).pop();
                              Future.delayed(const Duration(milliseconds: 120), () {
                                TLoaders.successSnackBar(
                                  title: isEn ? 'Success' : 'Thành công',
                                  message: isEn
                                      ? 'Phone number updated successfully!'
                                      : 'Đã cập nhật số điện thoại thành công!',
                                );
                              });
                            } catch (e) {
                              setModalState(() => saving = false);
                              TLoaders.errorSnackBar(
                                title: isEn ? 'Error' : 'Lỗi',
                                message: e.toString(),
                              );
                            }
                          },
                    child: saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            isEn ? 'Save phone number' : 'Lưu số điện thoại',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = UserController.instance;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final cardColor = dark ? const Color(0xFF14201B) : Colors.white;
    final subtleBg = dark ? const Color(0xFF1B2B24) : const Color(0xFFF3F6F4);
    final accentColor = dark ? const Color(0xFFD5E5D8) : const Color(0xFF173E32);
    final borderColor =
        dark ? const Color(0xFF24362D) : const Color(0xFFE5EAE6);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor:
            dark ? const Color(0xFF0C1612) : const Color(0xFFF2F5F3),
        body: Obx(() {
          final user = controller.user.value;
          final displayName = user.fullName.trim().isEmpty
              ? (isEn ? 'VELORA Customer' : 'Khách hàng VELORA')
              : user.fullName.trim();

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // 1. VELORA Signature Deep Forest Green Profile Header
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF0A1F18),
                        Color(0xFF143A2E),
                        Color(0xFF1E4F3F),
                      ],
                    ),
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(28),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x1F091D16),
                        blurRadius: 18,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Material(
                                    color: Colors.white.withValues(alpha: 0.12),
                                    shape: CircleBorder(
                                      side: BorderSide(
                                        color: Colors.white
                                            .withValues(alpha: 0.18),
                                      ),
                                    ),
                                    child: InkWell(
                                      customBorder: const CircleBorder(),
                                      onTap: () => Navigator.maybePop(context),
                                      child: const SizedBox(
                                        width: 38,
                                        height: 38,
                                        child: Icon(
                                          Icons.arrow_back_ios_new_rounded,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      isEn ? 'Edit Profile' : 'Hồ sơ cá nhân',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 38),
                                ],
                              ),
                              const SizedBox(height: 18),
                              GestureDetector(
                                onTap: controller.uploadUserProfilePicture,
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(3),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: const Color(0xFFDDEABB),
                                          width: 2,
                                        ),
                                      ),
                                      child: controller.imageUploading.value
                                          ? const TShimmerEffect(
                                              width: 86,
                                              height: 86,
                                              radius: 43,
                                            )
                                          : TCircularImage(
                                              image: user.profilePicture.isEmpty
                                                  ? TImages.user
                                                  : user.profilePicture,
                                              width: 86,
                                              height: 86,
                                              padding: 0,
                                              fit: BoxFit.cover,
                                              isNetworkImage: user
                                                  .profilePicture.isNotEmpty,
                                            ),
                                    ),
                                    Positioned(
                                      right: -2,
                                      bottom: -2,
                                      child: Container(
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFDDEABB),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: const Color(0xFF143A2E),
                                            width: 2.4,
                                          ),
                                        ),
                                        child: const Icon(
                                          Iconsax.camera,
                                          size: 15,
                                          color: Color(0xFF102B23),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                displayName,
                                textAlign: TextAlign.center,
                                softWrap: true,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                  color: Colors.white,
                                ),
                              ),
                              if (user.email.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  user.email,
                                  textAlign: TextAlign.center,
                                  softWrap: true,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Colors.white.withValues(alpha: 0.78),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: controller.uploadUserProfilePicture,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFFDDEABB),
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.10),
                                  side: BorderSide(
                                    color: const Color(0xFFDDEABB)
                                        .withValues(alpha: 0.36),
                                  ),
                                  minimumSize: const Size(0, 34),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 7,
                                  ),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                                icon:
                                    const Icon(Iconsax.gallery_edit, size: 14),
                                label: Text(
                                  isEn ? 'Change photo' : 'Đổi ảnh đại diện',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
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

                // 2. Unified Branded Detail Cards
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 36),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionTitle(
                            context,
                            isEn ? 'Personal Information' : 'Thông tin cá nhân',
                          ),
                          const SizedBox(height: 8),
                          _groupCard(
                            cardColor: cardColor,
                            borderColor: borderColor,
                            children: [
                              _ProfileDetailRow(
                                icon: Iconsax.user,
                                iconColor: accentColor,
                                iconBg: subtleBg,
                                label: isEn ? 'Full Name' : 'Họ và tên',
                                value: user.fullName.trim().isEmpty
                                    ? '—'
                                    : user.fullName.trim(),
                                actionLabel: isEn ? 'Edit' : 'Sửa',
                                onTap: () async {
                                  await Get.to(() => const ChangeName());
                                  controller.user.refresh();
                                },
                              ),
                              _divider(borderColor),
                              _ProfileDetailRow(
                                icon: Iconsax.personalcard,
                                iconColor: accentColor,
                                iconBg: subtleBg,
                                label: isEn ? 'Username' : 'Tên tài khoản',
                                value: user.username.isEmpty
                                    ? '—'
                                    : '@${user.username}',
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          _sectionTitle(
                            context,
                            isEn ? 'Contact Information' : 'Thông tin liên hệ',
                          ),
                          const SizedBox(height: 8),
                          _groupCard(
                            cardColor: cardColor,
                            borderColor: borderColor,
                            children: [
                              _ProfileDetailRow(
                                icon: Iconsax.sms,
                                iconColor: accentColor,
                                iconBg: subtleBg,
                                label: 'Email',
                                value: user.email.isEmpty ? '—' : user.email,
                                badgeText: isEn ? 'Verified' : 'Đã xác thực',
                              ),
                              _divider(borderColor),
                              _ProfileDetailRow(
                                icon: Iconsax.call,
                                iconColor: accentColor,
                                iconBg: subtleBg,
                                label: isEn ? 'Phone Number' : 'Số điện thoại',
                                value: user.phoneNumber.trim().isEmpty
                                    ? (isEn ? 'Not added yet' : 'Chưa cập nhật')
                                    : user.phoneNumber.trim(),
                                actionLabel: isEn ? 'Edit' : 'Sửa',
                                onTap: () => _editPhoneNumber(context, controller),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          _sectionTitle(
                            context,
                            isEn ? 'Account & Security' : 'Định danh & Bảo mật',
                          ),
                          const SizedBox(height: 8),
                          _groupCard(
                            cardColor: cardColor,
                            borderColor: borderColor,
                            children: [
                              _ProfileDetailRow(
                                icon: Iconsax.key,
                                iconColor: accentColor,
                                iconBg: subtleBg,
                                label: isEn ? 'Account ID' : 'Mã tài khoản',
                                value: user.id.isEmpty ? '—' : user.id,
                                monospaceValue: true,
                                actionLabel: isEn ? 'Copy' : 'Sao chép',
                                onTap: user.id.isEmpty
                                    ? null
                                    : () async {
                                        await Clipboard.setData(
                                          ClipboardData(text: user.id),
                                        );
                                        TLoaders.successSnackBar(
                                          title: isEn ? 'Copied' : 'Đã sao chép',
                                          message: isEn
                                              ? 'Account ID copied to clipboard.'
                                              : 'Đã sao chép mã tài khoản của bạn.',
                                        );
                                      },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Danger zone: Close account
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: controller.deleteAccountWarningPopup,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFB91C1C),
                                backgroundColor: cardColor,
                                side: BorderSide(
                                  color: const Color(0xFFB91C1C)
                                      .withValues(alpha: 0.28),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 13),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: const Icon(Iconsax.user_remove, size: 18),
                              label: const ShopText(
                                'Close Account',
                                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Text(
          text,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      );

  Widget _groupCard({
    required Color cardColor,
    required Color borderColor,
    required List<Widget> children,
  }) =>
      Material(
        color: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      );

  Widget _divider(Color color) =>
      Divider(height: 1, indent: 60, endIndent: 14, color: color);
}

class _ProfileDetailRow extends StatelessWidget {
  const _ProfileDetailRow({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.value,
    this.actionLabel,
    this.badgeText,
    this.monospaceValue = false,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String value;
  final String? actionLabel;
  final String? badgeText;
  final bool monospaceValue;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 17, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    softWrap: true,
                    style: TextStyle(
                      fontSize: monospaceValue ? 12.5 : 14,
                      fontWeight: FontWeight.w600,
                      fontFamily: monospaceValue ? 'monospace' : null,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (badgeText != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                decoration: BoxDecoration(
                  color: dark
                      ? const Color(0xFF1B2E24)
                      : const Color(0xFFEDF4EF),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badgeText!,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: dark
                        ? const Color(0xFFD5E5D8)
                        : const Color(0xFF173E32),
                  ),
                ),
              ),
            if (actionLabel != null && onTap != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  actionLabel!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: iconColor,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
