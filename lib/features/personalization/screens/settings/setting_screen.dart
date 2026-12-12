import 'package:cached_network_image/cached_network_image.dart';
import 'package:fashion_business_app/common/widgets/dialogs/velora_confirm_dialog.dart';
import 'package:fashion_business_app/common/widgets/glass/shop_overlays.dart';
import 'package:fashion_business_app/common/widgets/list_tiles/loyalty_coins_tile.dart';
import 'package:fashion_business_app/common/widgets/product/badges/shop_count_badge.dart';
import 'package:fashion_business_app/common/widgets/shimmer/shimmer.dart';
import 'package:fashion_business_app/data/repositories/authentication/authentication_repository.dart';
import 'package:fashion_business_app/features/personalization/controllers/address_controller.dart';
import 'package:fashion_business_app/features/personalization/controllers/user_controller.dart';
import 'package:fashion_business_app/features/personalization/screens/account/coupons_screen.dart';
import 'package:fashion_business_app/features/personalization/screens/account/demo_bank_screen.dart';
import 'package:fashion_business_app/features/personalization/screens/account/notifications_screen.dart';
import 'package:fashion_business_app/features/personalization/screens/account/privacy_screen.dart';
import 'package:fashion_business_app/features/personalization/screens/address/address_screen.dart';
import 'package:fashion_business_app/features/personalization/screens/preferences/shopper_onboarding.dart';
import 'package:fashion_business_app/features/personalization/screens/profile/profile_screen.dart';
import 'package:fashion_business_app/features/personalization/services/account_activity.dart';
import 'package:fashion_business_app/features/personalization/services/customer_benefits.dart';
import 'package:fashion_business_app/features/shop/controllers/product/cart_controller.dart';
import 'package:fashion_business_app/features/shop/controllers/product/favourite_controller.dart';
import 'package:fashion_business_app/features/shop/screens/cart/cart_screen.dart';
import 'package:fashion_business_app/features/shop/screens/order/order.dart';
import 'package:fashion_business_app/features/shop/screens/order/return_request_screen.dart';
import 'package:fashion_business_app/features/shop/screens/support_chat/velora_support_chat_screen.dart';
import 'package:fashion_business_app/features/shop/screens/wishlist/wishlish_screen.dart';
import 'package:fashion_business_app/navigation_menu.dart';
import 'package:fashion_business_app/utils/localization/shop_locale.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

Color _accountAccent(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFDDEABB)
        : const Color(0xFF173E32);

Color _accountSurface(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF14211B)
        : Colors.white;

Color _accountSurfaceSubtle(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF1C2F27)
        : const Color(0xFFEAF2ED);

Color _accountHeaderStrip(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF182922)
        : const Color(0xFFF4F8F5);

Color _accountBorder(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF253A30)
        : const Color(0xFFE1E9E3);

Color _accountDivider(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF20332A)
        : const Color(0xFFECF1ED);

List<BoxShadow>? _accountCardShadow(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? null
        : const [
            BoxShadow(
              color: Color(0x080D241C),
              blurRadius: 14,
              offset: Offset(0, 4),
            ),
          ];

class SettingScreen extends StatelessWidget {
  const SettingScreen({super.key});

  void _openSupportChat() {
    if (Get.isRegistered<NavigationController>()) {
      Get.find<NavigationController>().selectedIndex.value = 2;
    } else {
      Get.to(() => const VeloraSupportChatScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final localeCode = isEn ? 'en' : 'vi';
    final activity = AccountActivity.current;
    final benefits =
        Get.isRegistered<CustomerBenefits>() ? CustomerBenefits.instance : null;
    final favourites = Get.isRegistered<FavouritesController>()
        ? FavouritesController.instance
        : null;
    final user =
        Get.isRegistered<UserController>() ? UserController.instance : null;
    final addresses = Get.isRegistered<AddressController>()
        ? AddressController.instance
        : null;
    final cart =
        Get.isRegistered<CartController>() ? CartController.instance : null;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor:
            dark ? const Color(0xFF0C1612) : const Color(0xFFF2F5F3),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              // 1. VELORA Signature Deep Forest Green Hero Header
              _VeloraMemberHeroHeader(
                isEn: isEn,
                user: user,
                activity: activity,
                benefits: benefits,
                favourites: favourites,
              ),

              // 2. Structured Account Content Cards
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      12,
                      16,
                      36 + MediaQuery.paddingOf(context).bottom,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _AccountOrdersCard(isEn: isEn, activity: activity),
                        const SizedBox(height: 16),

                        // Privileges & Wallet section
                        _AccountSection(
                          title: isEn
                              ? 'Privileges & wallet'
                              : 'Đặc quyền & Ví thành viên',
                          rows: [
                            if (activity != null) const CoinWalletCard(),
                            _AccountRow(
                              icon: Iconsax.wallet_3,
                              title: isEn ? 'VELORA Wallet' : 'Ví thanh toán Demo',
                              subtitle: isEn
                                  ? 'Instant checkout & automatic order refunds'
                                  : 'Thanh toán nhanh & hoàn tiền tự động khi hủy đơn',
                              value: benefits == null
                                  ? null
                                  : Obx(
                                      () => _AccountValue(
                                        formatShopMoney(
                                          benefits.balanceVnd / usdToVnd,
                                          language: localeCode,
                                        ),
                                      ),
                                    ),
                              onTap: () => Get.to(() => const DemoBankScreen()),
                            ),
                            _AccountRow(
                              icon: Iconsax.ticket_discount,
                              title: isEn ? 'Member coupons' : 'Kho mã ưu đãi',
                              subtitle: isEn
                                  ? 'Free shipping & sneaker discount tickets'
                                  : 'Vé miễn phí vận chuyển & giảm giá dòng giày mới',
                              value: benefits == null
                                  ? null
                                  : Obx(() {
                                      final available = benefits.coupons.where(
                                        (coupon) =>
                                            !benefits.used.contains(coupon.id) &&
                                            benefits
                                                .now()
                                                .isBefore(coupon.expires),
                                      );
                                      return _AccountPillBadge(
                                        '${available.length}',
                                      );
                                    }),
                              onTap: () => Get.to(() => const CouponsScreen()),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Shopping & Concierge section
                        _AccountSection(
                          title: isEn
                              ? 'Shopping & concierge'
                              : 'Mua sắm & Hỗ trợ',
                          rows: [
                            _AccountRow(
                              icon: Iconsax.shopping_bag,
                              title: isEn ? 'My cart' : 'Giỏ hàng của tôi',
                              subtitle: isEn
                                  ? 'Review selected pairs & apply vouchers'
                                  : 'Kiểm tra đôi giày đã chọn & áp mã giảm giá',
                              value: cart == null
                                  ? null
                                  : Obx(
                                      () => _AccountValue(
                                        '${cart.noOfCartItem.value}',
                                      ),
                                    ),
                              onTap: () => Get.to(() => const CartScreen()),
                            ),
                            _AccountRow(
                              icon: Iconsax.location,
                              title: isEn
                                  ? 'Delivery addresses'
                                  : 'Địa chỉ nhận hàng',
                              detail: addresses == null
                                  ? Text(
                                      isEn
                                          ? 'Manage saved shipping destinations'
                                          : 'Quản lý sổ địa chỉ giao nhanh từ Kho Hà Nội',
                                    )
                                  : Obx(() {
                                      final selected =
                                          addresses.selectedAddress.value;
                                      final location = [
                                        selected.state,
                                        selected.city,
                                      ]
                                          .where(
                                            (part) => part.trim().isNotEmpty,
                                          )
                                          .join(', ');
                                      if (selected.id.isEmpty ||
                                          location.isEmpty) {
                                        return Text(
                                          isEn
                                              ? 'Manage saved shipping destinations'
                                              : 'Quản lý sổ địa chỉ giao nhanh từ Kho Hà Nội',
                                        );
                                      }
                                      return Text(
                                        location,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      );
                                    }),
                              value: activity == null
                                  ? null
                                  : Obx(
                                      () => _AccountValue(
                                        '${activity.addressCount.value}',
                                      ),
                                    ),
                              onTap: () => Get.to(() => const AddressScreen()),
                            ),
                            _AccountRow(
                              icon: Iconsax.message_text_1,
                              title: isEn
                                  ? 'Chat with VELORA'
                                  : 'Chat trực tiếp VELORA',
                              subtitle: isEn
                                  ? '1-on-1 EU sizing advice & return support'
                                  : 'Tư vấn chọn size EU 1-1 & hỗ trợ đổi trả nhanh',
                              value: activity == null
                                  ? null
                                  : Obx(
                                      () => _UnreadBadge(
                                        count: activity.chatUnread.value,
                                      ),
                                    ),
                              onTap: _openSupportChat,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Settings section
                        _AccountSection(
                          title: isEn ? 'Settings' : 'Thiết lập tài khoản',
                          rows: [
                            _AccountRow(
                              icon: Iconsax.language_square,
                              title: isEn
                                  ? 'Language & Currency'
                                  : 'Ngôn ngữ & Tiền tệ',
                              subtitle: isEn
                                  ? 'Switch between Vietnamese (₫) & English (\$)'
                                  : 'Chuyển đổi hiển thị Tiếng Việt (₫) và English (\$)',
                              value: _AccountPillBadge(
                                isEn ? 'EN · USD' : 'VI · VND',
                              ),
                              onTap: () => _showLanguageSheet(context),
                            ),
                            _AccountRow(
                              icon: Iconsax.setting_4,
                              title: isEn
                                  ? 'Shopping preferences'
                                  : 'Sở thích mua sắm',
                              subtitle: isEn
                                  ? 'Preferred sneaker lines & fit profile'
                                  : 'Cá nhân hóa dòng giày yêu thích & form chân',
                              onTap: () => Get.to(
                                () => const ShopperOnboarding(editing: true),
                              ),
                            ),
                            _AccountRow(
                              icon: Iconsax.security_card,
                              title: isEn
                                  ? 'Privacy & security'
                                  : 'Quyền riêng tư & Bảo mật',
                              subtitle: isEn
                                  ? 'Push notifications & account data protection'
                                  : 'Cài đặt thông báo đẩy & bảo vệ dữ liệu tài khoản',
                              onTap: () => Get.to(() => const PrivacyScreen()),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Logout Card
                        Container(
                          decoration: BoxDecoration(
                            color: _accountSurface(context),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: _accountBorder(context)),
                            boxShadow: _accountCardShadow(context),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(18),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () async {
                                final confirmed = await showVeloraConfirmDialog(
                                  context,
                                  title: 'Confirm Logout',
                                  message: 'Are you sure you want to log out?',
                                  confirmLabel: 'Logout',
                                  cancelLabel: 'Cancel',
                                  destructive: true,
                                );
                                if (confirmed == true) {
                                  AuthenticationRepository.instance.logout();
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.error
                                            .withValues(alpha: 0.10),
                                        borderRadius: BorderRadius.circular(11),
                                      ),
                                      child: Icon(
                                        Iconsax.logout,
                                        size: 18,
                                        color: theme.colorScheme.error,
                                      ),
                                    ),
                                    const SizedBox(width: 13),
                                    Expanded(
                                      child: ShopText(
                                        'Logout',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: theme.colorScheme.error,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 20,
                                      color: theme.colorScheme.error
                                          .withValues(alpha: 0.7),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            isEn
                                ? 'VELORA · Authentic Footwear Experience'
                                : 'VELORA · Cửa hàng Giày thể thao Chính hãng',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.2,
                              color: theme.colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.75),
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
        ),
      ),
    );
  }

  void _showLanguageSheet(BuildContext context) {
    showShopBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ShopText(
                    'Language',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              for (final entry in {
                'vi': 'Tiếng Việt · VND (₫)',
                'en': 'English · USD (\$)',
              }.entries)
                RadioListTile<String>(
                  value: entry.key,
                  groupValue: Get.locale?.languageCode ?? 'vi',
                  activeColor: const Color(0xFF173E32),
                  title: Text(
                    entry.value,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onChanged: (value) async {
                    Navigator.pop(sheet);
                    await Get.find<ShopLocale>().change(value!);
                    await AccountActivity.current?.syncPush();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Signature VELORA Deep Forest Green Architectural Header with Live Metrics Bar.
class _VeloraMemberHeroHeader extends StatelessWidget {
  const _VeloraMemberHeroHeader({
    required this.isEn,
    required this.user,
    required this.activity,
    required this.benefits,
    required this.favourites,
  });

  final bool isEn;
  final UserController? user;
  final AccountActivity? activity;
  final CustomerBenefits? benefits;
  final FavouritesController? favourites;

  @override
  Widget build(BuildContext context) {
    Widget buildAvatar() {
      final customer = user?.user.value;
      final name = customer?.fullName.trim() ?? '';
      final photo = customer?.profilePicture ?? '';
      final uploading = user?.imageUploading.value ?? false;

      final fallback = Container(
        color: const Color(0xFF1F4F3F),
        alignment: Alignment.center,
        child: name.isEmpty
            ? const Icon(Iconsax.user, color: Color(0xFFDDEABB), size: 26)
            : Text(
                name.characters.first.toUpperCase(),
                style: const TextStyle(
                  color: Color(0xFFDDEABB),
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
      );

      return Container(
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFFDDEABB),
            width: 1.8,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: ClipOval(
          child: SizedBox(
            width: 60,
            height: 60,
            child: uploading
                ? const TShimmerEffect(width: 60, height: 60, radius: 30)
                : photo.isEmpty
                    ? fallback
                    : CachedNetworkImage(
                        imageUrl: photo,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => fallback,
                        errorWidget: (_, __, ___) => fallback,
                      ),
          ),
        ),
      );
    }

    Widget buildIdentityText() {
      final customer = user?.user.value;
      final name = customer?.fullName.trim() ?? '';
      final email = customer?.email.trim() ?? '';

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name.isEmpty
                ? (isEn ? 'VELORA Member' : 'Khách hàng VELORA')
                : name,
            softWrap: true,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19.5,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              height: 1.2,
            ),
          ),
          if (email.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              email,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.78),
                fontSize: 12.5,
              ),
            ),
          ],
          const SizedBox(height: 9),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: const Color(0xFFDDEABB).withValues(alpha: 0.34),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Iconsax.edit_2,
                  size: 12.5,
                  color: Color(0xFFDDEABB),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    isEn ? 'Edit profile' : 'Chỉnh sửa hồ sơ',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFDDEABB),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0A1F18),
            Color(0xFF143A2E),
            Color(0xFF1E4F3F),
          ],
          stops: [0.0, 0.55, 1.0],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1F091D16),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Subtle architectural radial highlight in top-right corner
          Positioned(
            top: -60,
            right: -45,
            child: IgnorePointer(
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFDDEABB).withValues(alpha: 0.14),
                      const Color(0xFFDDEABB).withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Top Bar: Brand Member Pill + Notification & Profile Settings
                      Row(
                        children: [
                          Expanded(
                            child: activity != null
                                ? Obx(() {
                                    final isVip = activity!.orderCount >= 3;
                                    return _HeroMemberBadge(isVip: isVip);
                                  })
                                : const _HeroMemberBadge(isVip: false),
                          ),
                          const SizedBox(width: 8),
                          if (activity != null)
                            Obx(
                              () => _HeroCircleAction(
                                tooltip: 'Notifications'.tr,
                                onTap: () =>
                                    Get.to(() => const NotificationsScreen()),
                                child: ShopCountBadge(
                                  count: activity!.unread,
                                  child: const Icon(
                                    Iconsax.notification,
                                    color: Colors.white,
                                    size: 19,
                                  ),
                                ),
                              ),
                            )
                          else
                            _HeroCircleAction(
                              tooltip: 'Notifications'.tr,
                              onTap: () =>
                                  Get.to(() => const NotificationsScreen()),
                              child: const Icon(
                                Iconsax.notification,
                                color: Colors.white,
                                size: 19,
                              ),
                            ),
                          const SizedBox(width: 8),
                          _HeroCircleAction(
                            tooltip: 'Profile',
                            onTap: () => Get.to(() => const ProfileScreen()),
                            child: const Icon(
                              Iconsax.setting_2,
                              color: Colors.white,
                              size: 19,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Member Identity Row
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => Get.to(() => const ProfileScreen()),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                ExcludeSemantics(
                                  child: user == null
                                      ? buildAvatar()
                                      : Obx(buildAvatar),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: user == null
                                      ? buildIdentityText()
                                      : Obx(buildIdentityText),
                                ),
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.10),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.chevron_right_rounded,
                                    color: Colors.white,
                                    size: 19,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Embedded 3-Column Live Metrics Bar (Đơn hàng · Yêu thích · Voucher)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.16),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _HeroStatCell(
                                label: isEn ? 'Orders' : 'Đơn hàng',
                                valueWidget: activity != null
                                    ? Obx(
                                        () => _HeroStatNumber(
                                          '${activity!.orderCount}',
                                        ),
                                      )
                                    : const _HeroStatNumber('0'),
                                onTap: () => Get.to(() => const OrderScreen()),
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 28,
                              color: Colors.white.withValues(alpha: 0.16),
                            ),
                            Expanded(
                              child: _HeroStatCell(
                                label: isEn ? 'Wishlist' : 'Yêu thích',
                                valueWidget: favourites != null
                                    ? Obx(
                                        () => _HeroStatNumber(
                                          '${favourites!.favourites.values.where((v) => v).length}',
                                        ),
                                      )
                                    : const _HeroStatNumber('0'),
                                onTap: () => Get.to(() => const WishList()),
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 28,
                              color: Colors.white.withValues(alpha: 0.16),
                            ),
                            Expanded(
                              child: _HeroStatCell(
                                label: 'Voucher',
                                valueWidget: benefits != null
                                    ? Obx(() {
                                        final avail = benefits!.coupons
                                            .where(
                                              (c) =>
                                                  !benefits!.used
                                                      .contains(c.id) &&
                                                  benefits!
                                                      .now()
                                                      .isBefore(c.expires),
                                            )
                                            .length;
                                        return _HeroStatNumber('$avail');
                                      })
                                    : const _HeroStatNumber('0'),
                                onTap: () =>
                                    Get.to(() => const CouponsScreen()),
                              ),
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
        ],
      ),
    );
  }
}

class _HeroMemberBadge extends StatelessWidget {
  const _HeroMemberBadge({required this.isVip});

  final bool isVip;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFFDDEABB).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: const Color(0xFFDDEABB).withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isVip ? Iconsax.verify5 : Icons.verified_rounded,
              size: 13,
              color: const Color(0xFFDDEABB),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                isVip ? 'VELORA VIP' : 'VELORA MEMBER',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFDDEABB),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCircleAction extends StatelessWidget {
  const _HeroCircleAction({
    required this.tooltip,
    required this.onTap,
    required this.child,
  });

  final String tooltip;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.10),
        shape: CircleBorder(
          side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 38,
            height: 38,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _HeroStatNumber extends StatelessWidget {
  const _HeroStatNumber(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 22,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFFDDEABB),
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroStatCell extends StatelessWidget {
  const _HeroStatCell({
    required this.label,
    required this.valueWidget,
    required this.onTap,
  });

  final String label;
  final Widget valueWidget;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              valueWidget,
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.90),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountOrdersCard extends StatelessWidget {
  const _AccountOrdersCard({required this.isEn, required this.activity});

  final bool isEn;
  final AccountActivity? activity;

  @override
  Widget build(BuildContext context) {
    final accent = _accountAccent(context);
    final steps = [
      (Iconsax.clock, isEn ? 'Pending' : 'Chờ xác nhận', 'pending'),
      (Iconsax.box_tick, isEn ? 'Packing' : 'Đang chuẩn bị', 'processing'),
      (Iconsax.truck_fast, isEn ? 'Shipping' : 'Đang giao', 'shipped'),
      (
        Iconsax.refresh_circle,
        isEn ? '7-day returns' : 'Đổi trả 7 ngày',
        null,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: _accountSurface(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _accountBorder(context)),
        boxShadow: _accountCardShadow(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Tinted Card Header Strip
          Container(
            padding: const EdgeInsets.fromLTRB(15, 10, 10, 10),
            color: _accountHeaderStrip(context),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: const Color(0xFF173E32),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Iconsax.bag_tick_2,
                    size: 15,
                    color: Color(0xFFDDEABB),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isEn ? 'Order tracking' : 'Theo dõi đơn mua',
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                Flexible(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: accent,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                    ),
                    onPressed: () => Get.to(() => const OrderScreen()),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            isEn ? 'View history' : 'Xem lịch sử',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 17,
                          color: accent,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: _accountDivider(context)),

          // 4 Pipeline Tiles
          LayoutBuilder(
            builder: (context, constraints) {
              final largeText =
                  MediaQuery.textScalerOf(context).scale(12) >= 18;
              final columns = largeText ? 2 : 4;
              const horizontalPadding = 8.0;
              final tileWidth =
                  (constraints.maxWidth - 2 * horizontalPadding) / columns;
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 8,
                ),
                child: Wrap(
                  runSpacing: 4,
                  children: [
                    for (var i = 0; i < steps.length; i++)
                      SizedBox(
                        width: tileWidth,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: steps[i].$3 == null
                                ? () => Get.to(
                                      () => const MyReturnRequestsScreen(),
                                    )
                                : () => Get.to(
                                      () => OrderScreen(initialFilter: i + 1),
                                    ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 6,
                              ),
                              child: Column(
                                children: [
                                  Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: _accountSurfaceSubtle(context),
                                          borderRadius:
                                              BorderRadius.circular(13),
                                        ),
                                        child: Icon(
                                          steps[i].$1,
                                          color: accent,
                                          size: 20,
                                        ),
                                      ),
                                      if (activity != null &&
                                          steps[i].$3 != null)
                                        Positioned(
                                          top: -4,
                                          right: -6,
                                          child: Obx(
                                            () => _UnreadBadge(
                                              count: activity!
                                                      .counts[steps[i].$3] ??
                                                  0,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    steps[i].$2,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      height: 1.25,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          if (activity != null)
            Obx(() {
              final received = activity!.counts['received'] ?? 0;
              if (received == 0) return const SizedBox.shrink();
              return Column(
                children: [
                  Divider(height: 1, color: _accountDivider(context)),
                  _AccountRow(
                    icon: Iconsax.star1,
                    title: isEn
                        ? 'Review delivered orders'
                        : 'Đánh giá đơn đã giao',
                    subtitle: isEn
                        ? 'Earn +1,000 VELORA Coins per pair reviewed'
                        : 'Nhận ngay +1.000 Xu VELORA cho mỗi đôi đánh giá',
                    value: _AccountPillBadge('$received'),
                    onTap: () =>
                        Get.to(() => const OrderScreen(initialFilter: 4)),
                  ),
                ],
              );
            }),
        ],
      ),
    );
  }
}

class _AccountSection extends StatelessWidget {
  const _AccountSection({required this.title, required this.rows});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
          child: Semantics(
            header: true,
            child: Text(
              title.toUpperCase(),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.7,
              ),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: _accountSurface(context),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _accountBorder(context)),
            boxShadow: _accountCardShadow(context),
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: Colors.transparent,
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      indent: 64,
                      endIndent: 14,
                      color: _accountDivider(context),
                    ),
                  rows[i],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.detail,
    this.value,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Widget? detail;
  final Widget? value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final subWidget = detail ??
        (subtitle != null
            ? Text(
                subtitle!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              )
            : null);

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 58),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _accountSurfaceSubtle(context),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 19, color: _accountAccent(context)),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subWidget != null) ...[
                      const SizedBox(height: 2.5),
                      DefaultTextStyle(
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontSize: 12,
                          height: 1.3,
                          fontFamily: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.fontFamily,
                        ),
                        child: subWidget,
                      ),
                    ],
                  ],
                ),
              ),
              if (value != null) ...[
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 112),
                  child: value!,
                ),
              ],
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                size: 19,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountValue extends StatelessWidget {
  const _AccountValue(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        textAlign: TextAlign.end,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: _accountAccent(context),
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      );
}

class _AccountPillBadge extends StatelessWidget {
  const _AccountPillBadge(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF1E342B) : const Color(0xFFEAF2ED),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: _accountAccent(context),
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5.5, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFD92D3E),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9.5,
          height: 1.1,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
