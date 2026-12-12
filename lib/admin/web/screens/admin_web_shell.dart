import 'package:fashion_business_app/admin/web/controllers/admin_web_controller.dart';
import 'package:fashion_business_app/admin/web/data/admin_web_models.dart';
import 'package:fashion_business_app/admin/web/theme/admin_theme.dart';
import 'package:fashion_business_app/admin/web/views/banners_view.dart';
import 'package:fashion_business_app/admin/web/views/brands_view.dart';
import 'package:fashion_business_app/admin/web/views/categories_view.dart';
import 'package:fashion_business_app/admin/web/views/dashboard_view.dart';
import 'package:fashion_business_app/admin/web/views/featured_reels_view.dart';
import 'package:fashion_business_app/admin/web/views/notifications_view.dart';
import 'package:fashion_business_app/admin/web/views/orders_view.dart';
import 'package:fashion_business_app/admin/web/views/products_view.dart';
import 'package:fashion_business_app/admin/web/views/returns_view.dart';
import 'package:fashion_business_app/admin/web/views/reviews_view.dart';
import 'package:fashion_business_app/admin/web/views/support_chat_view.dart';
import 'package:fashion_business_app/admin/web/views/users_view.dart';
import 'package:fashion_business_app/admin/web/views/vouchers_view.dart';
import 'package:fashion_business_app/data/repositories/authentication/authentication_repository.dart';
import 'package:fashion_business_app/utils/constants/admin_config.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class AdminWebShell extends StatefulWidget {
  const AdminWebShell({super.key, this.initialSection});

  final AdminSection? initialSection;

  @override
  State<AdminWebShell> createState() => _AdminWebShellState();
}

class _AdminWebShellState extends State<AdminWebShell> {
  late final AdminWebController _controller;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<AdminWebController>()
        ? Get.find<AdminWebController>()
        : Get.put(AdminWebController());
    if (widget.initialSection != null) {
      _controller.selectSection(widget.initialSection!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 1080;

    return Theme(
      data: AdminTheme.light,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: AdminColors.canvas,
        drawer: isDesktop
            ? null
            : Drawer(
                width: 264,
                backgroundColor: AdminColors.sidebar,
                child: _AdminSidebar(
                  controller: _controller,
                  onItemTapped: () => Navigator.of(context).pop(),
                ),
              ),
        body: Row(
          children: [
            if (isDesktop)
              SizedBox(
                width: 256,
                child: _AdminSidebar(controller: _controller),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _AdminTopBar(
                    controller: _controller,
                    showMenuButton: !isDesktop,
                    onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                  Expanded(
                    child: Obx(() {
                      if (_controller.isLoading.value) {
                        return const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(
                                color: AdminColors.forest,
                                strokeWidth: 2.5,
                              ),
                              SizedBox(height: 16),
                              AdminText(
                                'Đang đồng bộ dữ liệu cửa hàng...',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: AdminColors.inkSecondary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      if (_controller.errorMessage.value.isNotEmpty &&
                          _controller.products.isEmpty &&
                          _controller.users.isEmpty) {
                        return AdminEmptyState(
                          icon: Iconsax.warning_2,
                          title: 'Không thể tải dữ liệu',
                          subtitle: _controller.errorMessage.value,
                          action: AdminPrimaryButton(
                            label: 'Thử tải lại',
                            icon: Iconsax.refresh,
                            onPressed: _controller.loadAll,
                          ),
                        );
                      }

                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        layoutBuilder: (current, previous) =>
                            current ?? const SizedBox.shrink(),
                        child: KeyedSubtree(
                          key: ValueKey(_controller.activeSection.value),
                          child: SizedBox.expand(
                            child: Localizations.override(
                              context: context,
                              locale: Locale(
                                _controller.isVi.value ? 'vi' : 'en',
                              ),
                              child: _buildActiveView(
                                _controller.activeSection.value,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveView(AdminSection section) {
    switch (section) {
      case AdminSection.dashboard:
      case AdminSection.finance:
        return AdminDashboardView(controller: _controller);
      case AdminSection.orders:
        return AdminOrdersView(controller: _controller);
      case AdminSection.returns:
        return AdminReturnsView(controller: _controller);
      case AdminSection.supportChat:
        return AdminSupportChatView(controller: _controller);
      case AdminSection.products:
        return AdminProductsView(controller: _controller);
      case AdminSection.featured:
        return AdminFeaturedReelsView(controller: _controller);
      case AdminSection.vouchers:
        return AdminVouchersView(controller: _controller);
      case AdminSection.brands:
        return AdminBrandsView(controller: _controller);
      case AdminSection.categories:
        return AdminCategoriesView(controller: _controller);
      case AdminSection.banners:
        return AdminBannersView(controller: _controller);
      case AdminSection.users:
        return AdminUsersView(controller: _controller);
      case AdminSection.reviews:
        return AdminReviewsView(controller: _controller);
      case AdminSection.notifications:
        return AdminNotificationsView(controller: _controller);
    }
  }
}

class _AdminTopBar extends StatelessWidget {
  const _AdminTopBar({
    required this.controller,
    required this.showMenuButton,
    required this.onMenuTap,
  });

  final AdminWebController controller;
  final bool showMenuButton;
  final VoidCallback onMenuTap;

  String _titleFor(AdminSection section) {
    final vi = controller.isVi.value;
    switch (section) {
      case AdminSection.dashboard:
      case AdminSection.finance:
        return vi ? 'Tổng quan & Doanh thu' : 'Overview & Revenue';
      case AdminSection.orders:
        return vi ? 'Đơn hàng' : 'Orders';
      case AdminSection.returns:
        return vi ? 'Đổi trả' : 'Returns';
      case AdminSection.supportChat:
        return vi ? 'Tin nhắn' : 'Messages';
      case AdminSection.products:
        return vi ? 'Sản phẩm' : 'Products';
      case AdminSection.featured:
        return vi ? 'Video Nổi bật' : 'Featured Videos';
      case AdminSection.vouchers:
        return vi ? 'Mã giảm giá' : 'Vouchers';
      case AdminSection.brands:
        return vi ? 'Thương hiệu' : 'Brands';
      case AdminSection.categories:
        return vi ? 'Danh mục' : 'Categories';
      case AdminSection.banners:
        return vi ? 'Banner' : 'Banners';
      case AdminSection.users:
        return vi ? 'Khách hàng' : 'Customers';
      case AdminSection.reviews:
        return vi ? 'Đánh giá' : 'Reviews';
      case AdminSection.notifications:
        return vi ? 'Thông báo' : 'Notifications';
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 680;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 16 : 28,
        vertical: 12,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: AdminColors.border),
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 10,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showMenuButton) ...[
                _HeaderIconBtn(
                  icon: Iconsax.menu_1,
                  tooltip: adminTrNullable('Menu'),
                  onPressed: onMenuTap,
                ),
                const SizedBox(width: 12),
              ],
              if (!compact) ...[
                const AdminText(
                  'VELORA Admin',
                  verbatim: true,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AdminColors.inkMuted,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    '/',
                    style: TextStyle(
                      fontSize: 13,
                      color: AdminColors.borderStrong,
                    ),
                  ),
                ),
              ],
              Obx(
                () => AdminText(
                  _titleFor(controller.activeSection.value),
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                    color: AdminColors.ink,
                  ),
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(
                () => _SegmentedToggle(
                  leftLabel: 'VI',
                  rightLabel: 'EN',
                  leftSelected: controller.isVi.value,
                  onSelectLeft: () => controller.setLanguage(true),
                  onSelectRight: () => controller.setLanguage(false),
                ),
              ),
              const SizedBox(width: 8),
              Obx(
                () => _SegmentedToggle(
                  leftLabel: 'VND',
                  rightLabel: 'USD',
                  leftSelected: controller.showVnd.value,
                  onSelectLeft: () => controller.showVnd.value = true,
                  onSelectRight: () => controller.showVnd.value = false,
                ),
              ),
              const SizedBox(width: 8),
              Obx(
                () => _HeaderIconBtn(
                  tooltip: adminTrNullable('Làm mới dữ liệu'),
                  onPressed: controller.isRefreshing.value
                      ? null
                      : () => controller.loadAll(silent: true),
                  loading: controller.isRefreshing.value,
                  icon: Iconsax.refresh,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SegmentedToggle extends StatelessWidget {
  const _SegmentedToggle({
    required this.leftLabel,
    required this.rightLabel,
    required this.leftSelected,
    required this.onSelectLeft,
    required this.onSelectRight,
  });

  final String leftLabel;
  final String rightLabel;
  final bool leftSelected;
  final VoidCallback onSelectLeft;
  final VoidCallback onSelectRight;

  @override
  Widget build(BuildContext context) {
    Widget segment(String label, bool selected, VoidCallback onTap) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            border: selected
                ? Border.all(color: AdminColors.border)
                : Border.all(color: Colors.transparent),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x0A0F172A),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: AdminText(
            label,
            verbatim: true,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              color: selected ? AdminColors.forest : AdminColors.inkSecondary,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AdminColors.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AdminColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          segment(leftLabel, leftSelected, onSelectLeft),
          segment(rightLabel, !leftSelected, onSelectRight),
        ],
      ),
    );
  }
}

class _HeaderIconBtn extends StatelessWidget {
  const _HeaderIconBtn({
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.loading = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final btn = Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AdminColors.borderStrong),
          ),
          child: loading
              ? const SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AdminColors.forest,
                  ),
                )
              : Icon(icon, size: 16, color: AdminColors.ink),
        ),
      ),
    );
    if (tooltip == null || tooltip!.isEmpty) return btn;
    return Tooltip(message: tooltip!, child: btn);
  }
}

class _AdminSidebar extends StatelessWidget {
  const _AdminSidebar({
    required this.controller,
    this.onItemTapped,
  });

  final AdminWebController controller;
  final VoidCallback? onItemTapped;

  @override
  Widget build(BuildContext context) {
    final currentEmail = (Firebase.apps.isNotEmpty
            ? FirebaseAuth.instance.currentUser?.email
            : null) ??
        AdminConfig.adminEmail;

    return Container(
      decoration: const BoxDecoration(
        color: AdminColors.sidebar,
        border: Border(
          right: BorderSide(color: Color(0xFF1F332C)),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Brand header
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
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
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AdminColors.sage,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AdminText(
                          'VELORA',
                          style: TextStyle(
                            color: Color(0xFFF3F7F4),
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.8,
                          ),
                        ),
                        SizedBox(height: 1),
                        AdminText(
                          'ADMIN WEB',
                          style: TextStyle(
                            color: Color(0xFF9AB2A7),
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: Color(0xFF1F332C), height: 1),
            Expanded(
              child: Obx(() {
                final active = controller.activeSection.value;
                final vi = controller.isVi.value;
                return ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  children: [
                    _SidebarGroupLabel(vi ? 'TỔNG QUAN' : 'OVERVIEW'),
                    _SidebarItem(
                      icon: Iconsax.chart_2,
                      label: vi ? 'Tổng quan & Doanh thu' : 'Overview',
                      selected: active == AdminSection.dashboard ||
                          active == AdminSection.finance,
                      onTap: () => _go(AdminSection.dashboard),
                    ),
                    _SidebarGroupLabel(vi ? 'BÁN HÀNG' : 'COMMERCE'),
                    _SidebarItem(
                      icon: Iconsax.shopping_bag,
                      label: vi ? 'Đơn hàng' : 'Orders',
                      badge: controller.pendingOrdersCount > 0
                          ? '${controller.pendingOrdersCount}'
                          : null,
                      selected: active == AdminSection.orders,
                      onTap: () => _go(AdminSection.orders),
                    ),
                    _SidebarItem(
                      icon: Iconsax.refresh_circle,
                      label: vi ? 'Đổi trả' : 'Returns',
                      badge: controller.pendingReturnsCount > 0
                          ? '${controller.pendingReturnsCount}'
                          : null,
                      selected: active == AdminSection.returns,
                      onTap: () => _go(AdminSection.returns),
                    ),
                    _SidebarItem(
                      icon: Iconsax.message_text_1,
                      label: vi ? 'Tin nhắn' : 'Messages',
                      badge: controller.unreadSupportChatsCount > 0
                          ? '${controller.unreadSupportChatsCount}'
                          : null,
                      selected: active == AdminSection.supportChat,
                      onTap: () => _go(AdminSection.supportChat),
                    ),
                    _SidebarItem(
                      icon: Iconsax.box,
                      label: vi ? 'Sản phẩm' : 'Products',
                      selected: active == AdminSection.products,
                      onTap: () => _go(AdminSection.products),
                    ),
                    _SidebarItem(
                      icon: Iconsax.video_play,
                      label: vi ? 'Video Nổi bật' : 'Featured Videos',
                      selected: active == AdminSection.featured,
                      onTap: () => _go(AdminSection.featured),
                    ),
                    _SidebarItem(
                      icon: Iconsax.ticket_discount,
                      label: vi ? 'Mã giảm giá' : 'Vouchers',
                      selected: active == AdminSection.vouchers,
                      onTap: () => _go(AdminSection.vouchers),
                    ),
                    _SidebarItem(
                      icon: Iconsax.award,
                      label: vi ? 'Thương hiệu' : 'Brands',
                      selected: active == AdminSection.brands,
                      onTap: () => _go(AdminSection.brands),
                    ),
                    _SidebarItem(
                      icon: Iconsax.category,
                      label: vi ? 'Danh mục' : 'Categories',
                      selected: active == AdminSection.categories,
                      onTap: () => _go(AdminSection.categories),
                    ),
                    _SidebarItem(
                      icon: Iconsax.gallery,
                      label: vi ? 'Banner' : 'Banners',
                      selected: active == AdminSection.banners,
                      onTap: () => _go(AdminSection.banners),
                    ),
                    _SidebarGroupLabel(vi ? 'KHÁCH HÀNG' : 'CUSTOMERS'),
                    _SidebarItem(
                      icon: Iconsax.people,
                      label: vi ? 'Khách hàng' : 'Customers',
                      selected: active == AdminSection.users,
                      onTap: () => _go(AdminSection.users),
                    ),
                    _SidebarItem(
                      icon: Iconsax.star,
                      label: vi ? 'Đánh giá' : 'Reviews',
                      selected: active == AdminSection.reviews,
                      onTap: () => _go(AdminSection.reviews),
                    ),
                    _SidebarItem(
                      icon: Iconsax.notification_bing,
                      label: vi ? 'Thông báo' : 'Notifications',
                      selected: active == AdminSection.notifications,
                      onTap: () => _go(AdminSection.notifications),
                    ),
                  ],
                );
              }),
            ),
            const Divider(color: Color(0xFF1F332C), height: 1),
            // Admin account footer
            Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              color: const Color(0xFF0D1815),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AdminColors.sidebarSelected,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AdminColors.sage.withValues(alpha: 0.25),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const AdminText(
                          'A',
                          style: TextStyle(
                            color: AdminColors.sage,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const AdminText(
                              'Quản trị viên',
                              style: TextStyle(
                                color: Color(0xFFF3F7F4),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            AdminText(
                              currentEmail,
                              verbatim: true,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF8CA398),
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Tooltip(
                        message: adminTr('Đăng xuất'),
                        child: IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () async {
                            final confirm = await showAdminConfirmDialog(
                              context,
                              title: 'Đăng xuất quản trị?',
                              message:
                                  'Bạn có chắc chắn muốn đăng xuất khỏi cổng quản trị VELORA?',
                              confirmLabel: 'Đăng xuất',
                            );
                            if (confirm) {
                              if (Get.isRegistered<AdminWebController>()) {
                                Get.delete<AdminWebController>(force: true);
                              }
                              await AuthenticationRepository.instance
                                  .logoutAdmin();
                            }
                          },
                          icon: const Icon(
                            Iconsax.logout,
                            size: 17,
                            color: Color(0xFFFCA5A5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _go(AdminSection section) {
    controller.selectSection(section);
    onItemTapped?.call();
  }
}

class _SidebarGroupLabel extends StatelessWidget {
  const _SidebarGroupLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 6),
      child: AdminText(
        text,
        style: const TextStyle(
          color: Color(0xFF7D968B),
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Material(
        color: selected ? AdminColors.sidebarSelected : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(9),
          hoverColor: const Color(0x14FFFFFF),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9.5),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 17,
                  color: selected
                      ? AdminColors.sage
                      : const Color(0xFFB5C7BE),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: AdminText(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color:
                          selected ? Colors.white : const Color(0xFFC5D4CC),
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 1.5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD92D3E),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: AdminText(
                      badge!,
                      verbatim: true,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        fontFeatures: [FontFeature.tabularFigures()],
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
}
