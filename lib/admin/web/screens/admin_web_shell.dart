import 'package:fashion_business_app/admin/web/controllers/admin_web_controller.dart';
import 'package:fashion_business_app/admin/web/data/admin_web_models.dart';
import 'package:fashion_business_app/admin/web/theme/admin_theme.dart';
import 'package:fashion_business_app/common/widgets/glass/shop_glass.dart';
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
import 'package:fashion_business_app/common/widgets/appbar/appbar.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
                width: 272,
                backgroundColor: AdminColors.canvas,
                child: _AdminSidebar(
                  controller: _controller,
                  onItemTapped: () => Navigator.of(context).pop(),
                ),
              ),
        body: Row(
          children: [
            if (isDesktop)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 0, 12),
                child: SizedBox(
                  width: 262,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: _AdminSidebar(controller: _controller),
                  ),
                ),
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
                                strokeWidth: 2.6,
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
                        duration: const Duration(milliseconds: 220),
                        // Only paint the incoming page; overlapping tables obscure labels.
                        layoutBuilder: (current, previous) => current ?? const SizedBox.shrink(),
                        child: KeyedSubtree(
                          key: ValueKey(_controller.activeSection.value),
                          child: SizedBox.expand(
                            child: Localizations.override(
                              context: context,
                              locale: Locale(_controller.isVi.value ? 'vi' : 'en'),
                              child: _buildActiveView(_controller.activeSection.value),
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
    return Padding(
      padding: EdgeInsets.fromLTRB(compact ? 16 : 28, 18, compact ? 16 : 28, 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16, runSpacing: 12,
        children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            if (showMenuButton) ...[
              ShopGlassIconButton(icon: Iconsax.menu_1, tooltip: adminTrNullable('Menu'), onPressed: onMenuTap),
              const SizedBox(width: 12),
            ],
            Obx(() => AdminText(_titleFor(controller.activeSection.value),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500,
                letterSpacing: 0, color: AdminColors.inkSecondary))),
          ]),
          Row(mainAxisSize: MainAxisSize.min, children: [
            Obx(() => SizedBox(width: 116, child: ShopFilterTabs(
              tabs: [
                ShopFilterTab(
                  label: adminTr('VI'),
                  selected: controller.isVi.value,
                  onTap: () => controller.setLanguage(true),
                  count: 0,
                ),
                ShopFilterTab(
                  label: adminTr('EN'),
                  selected: !controller.isVi.value,
                  onTap: () => controller.setLanguage(false),
                  count: 0,
                ),
              ],
            ))),
            const SizedBox(width: 8),
            Obx(() => SizedBox(width: 150, child: ShopFilterTabs(
              tabs: [
                ShopFilterTab(
                  label: adminTr('VND'),
                  selected: controller.showVnd.value,
                  onTap: () => controller.showVnd.value = true,
                  count: 0,
                ),
                ShopFilterTab(
                  label: adminTr('USD'),
                  selected: !controller.showVnd.value,
                  onTap: () => controller.showVnd.value = false,
                  count: 0,
                ),
              ],
            ))),
            const SizedBox(width: 8),
            Obx(() => ShopGlassIconButton.widget(
              tooltip: adminTrNullable('Làm mới dữ liệu'),
              onPressed: controller.isRefreshing.value ? null : () => controller.loadAll(silent: true),
              iconWidget: controller.isRefreshing.value
                  ? const SizedBox(width: 16, height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AdminColors.forest))
                  : const Icon(Iconsax.refresh, size: 18, color: AdminColors.ink),
            )),
          ]),
        ],
      ),
    );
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
    final currentEmail =
        FirebaseAuth.instance.currentUser?.email ?? AdminConfig.adminEmail;

    return Container(
      decoration: BoxDecoration(color: AdminColors.sidebar,
        borderRadius: BorderRadius.circular(24)),
      child: SafeArea(
        child: Column(
          children: [
            // Brand header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AdminColors.sage.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AdminColors.sage.withValues(alpha: 0.35)),
                    ),
                    alignment: Alignment.center,
                    child: const AdminText(
                      'V',
                      style: TextStyle(
                        fontSize: 20,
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
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 3,
                          ),
                        ),
                        AdminText(
                          'ADMIN WEB',
                          style: TextStyle(
                            color: AdminColors.sage,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: Color(0xFF39504A), height: 1),
            Expanded(
              child: Obx(() {
                final active = controller.activeSection.value;
                final vi = controller.isVi.value;
                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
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
                      icon: Iconsax.category,
                      label: vi ? 'Danh mục' : 'Categories',
                      selected: active == AdminSection.categories,
                      onTap: () => _go(AdminSection.categories),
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
            // Admin account footer
            ShopGlass(
              dark: true,
              radius: 16,
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 17,
                        backgroundColor: AdminColors.sage,
                        child: AdminText(
                          'A',
                          style: TextStyle(
                            color: AdminColors.forestDark,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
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
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFFB5C8C0),
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: () async {
                        final confirm = await showAdminConfirmDialog(
                          context,
                          title: 'Đăng xuất quản trị?',
                          message: 'Bạn có chắc chắn muốn đăng xuất khỏi cổng quản trị VELORA?',
                          confirmLabel: 'Đăng xuất',
                        );
                        if (confirm) {
                          if (Get.isRegistered<AdminWebController>()) {
                            Get.delete<AdminWebController>(force: true);
                          }
                          await AuthenticationRepository.instance.logoutAdmin();
                        }
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: AdminColors.rose,
                        backgroundColor: AdminColors.roseBg,
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      icon: const Icon(Iconsax.logout, size: 15),
                      label: const AdminText(
                        'Đăng xuất',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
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
          color: Color(0xFFB5C8C0),
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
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
    final rowContent = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: selected ? Colors.white : const Color(0xFFD0DDD6),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AdminText(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? Colors.white : const Color(0xFFD0DDD6),
              ),
            ),
          ),
          if (badge != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AdminColors.rose,
                borderRadius: BorderRadius.circular(999),
              ),
              child: AdminText(
                badge!,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: selected
          ? ShopGlass(
              dark: true,
              radius: 13,
              color: AdminColors.sidebarSelected,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(13),
                  child: rowContent,
                ),
              ),
            )
          : Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(13),
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(13),
                hoverColor: const Color(0x16FFFFFF),
                child: rowContent,
              ),
            ),
    );
  }
}
