import 'package:fashion_business_app/common/widgets/tabs/shop_filter_tab.dart';
import 'package:fashion_business_app/common/widgets/tabs/shop_tab_body.dart';
import 'package:fashion_business_app/common/widgets/glass/shop_overlays.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fashion_business_app/common/widgets/appbar/appbar.dart';
import 'package:fashion_business_app/common/widgets/images/rounded_image.dart';
import 'package:fashion_business_app/data/repositories/orders/orders_repository.dart';
import 'package:fashion_business_app/data/repositories/products/product_reposotory.dart';
import 'package:fashion_business_app/features/personalization/screens/account/coupons_screen.dart';
import 'package:fashion_business_app/features/personalization/services/account_activity.dart';
import 'package:fashion_business_app/features/personalization/services/customer_benefits.dart';
import 'package:fashion_business_app/features/shop/models/order_model.dart';
import 'package:fashion_business_app/features/shop/screens/order/order_detail.dart';
import 'package:fashion_business_app/features/shop/screens/order/return_request_screen.dart';
import 'package:fashion_business_app/features/shop/screens/product_details/product_details.dart';
import 'package:fashion_business_app/features/shop/screens/product_reviews/product_review.dart';
import 'package:fashion_business_app/features/shop/screens/reels/velora_reels_screen.dart';
import 'package:fashion_business_app/utils/localization/shop_locale.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.loadOrders});
  final Future<List<OrderModel>> Function()? loadOrders;
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<OrderModel>> _orders;
  String _selectedTab = 'all';

  static const _tabs = [
    ('all', 'All'),
    ('order', 'Orders'),
    ('voucher', 'Vouchers'),
    ('review', 'Reviews'),
    ('product', 'New arrivals'),
    ('promo', 'VELORA'),
  ];

  @override
  void initState() {
    super.initState();
    _orders = widget.loadOrders?.call() ?? OrderRepository().fetchUserOrders();
  }

  Future<void> _reload() async {
    final request = widget.loadOrders?.call() ?? OrderRepository().fetchUserOrders();
    setState(() {
      _orders = request;
    });
    await AccountActivity.current?.syncPush();
    try {
      await request;
    } catch (_) {}
  }

  DateTime? _parseTimestamp(dynamic raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }

  ({IconData icon, String label}) _metaForKind(String kind) {
    switch (kind) {
      case 'order':
        return (icon: Iconsax.truck_fast, label: 'Orders');
      case 'voucher':
        return (icon: Iconsax.ticket_discount, label: 'Vouchers');
      case 'review':
        return (icon: Iconsax.star_1, label: 'Reviews');
      case 'return':
        return (icon: Iconsax.refresh_circle, label: 'Đổi trả');
      case 'product':
        return (icon: Iconsax.box, label: 'New arrivals');
      default:
        return (icon: Iconsax.notification_bing, label: 'VELORA');
    }
  }

  Future<void> _openNotice(
    Map<String, dynamic> notice,
    List<OrderModel> orders,
    AccountActivity activity,
  ) async {
    await activity.markRead(notice['documentId']);
    final docId = (notice['documentId'] ?? notice['id'] ?? '').toString();
    final kind = (notice['kind'] ?? '').toString();
    final targetId = (notice['targetId'] ?? '').toString();
    final titleVi = (notice['titleVi'] ?? '').toString().toLowerCase();
    final bodyVi = (notice['bodyVi'] ?? '').toString().toLowerCase();

    final isVideoCommentReply = kind == 'video_comment' ||
        docId.startsWith('video-reply-') ||
        titleVi.contains('bình luận video');
    final isVideoReelPush = kind == 'video_reel' ||
        docId.startsWith('sim-push-') ||
        docId.startsWith('auto-sim-') ||
        bodyVi.contains('tab nổi bật');

    if (kind == 'order' || kind == 'review_reminder') {
      final matches = orders.where((order) => order.id == targetId);
      if (matches.isNotEmpty) Get.to(() => OrderDetail(order: matches.first));
    } else if ((isVideoCommentReply || isVideoReelPush) &&
        targetId.isNotEmpty) {
      try {
        final product =
            await ProductRepository.instance.fetchProductById(targetId);
        if (mounted && product != null) {
          Get.to(
            () => VeloraReelsScreen(
              initialProduct: product,
              showBackButton: true,
              initialOpenComments: isVideoCommentReply,
            ),
          );
        }
      } catch (_) {}
    } else if (kind == 'product' && targetId.isNotEmpty) {
      try {
        final product =
            await ProductRepository.instance.fetchProductById(targetId);
        if (mounted && product != null) {
          Get.to(() => ProductDetail(product: product));
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: ShopText('Product no longer available.')),
          );
        }
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: ShopText('Product no longer available.')),
          );
        }
      }
    } else if (kind == 'return' || docId.startsWith('return-')) {
      if (mounted) {
        Get.to(
          () => MyReturnRequestsScreen(
            highlightRequestId: targetId.isNotEmpty ? targetId : null,
          ),
        );
      }
    } else if (kind == 'review' && targetId.isNotEmpty) {
      if (mounted) Get.to(() => ProductReview(productId: targetId));
    } else if (kind == 'voucher') {
      if (Get.isRegistered<CustomerBenefits>()) {
        await CustomerBenefits.instance.initialize();
      }
      if (mounted) Get.to(() => CouponsScreen(initialCouponCode: targetId));
    } else if (mounted) {
      final language = Localizations.localeOf(context).languageCode;
      showDialog<void>(context: context, builder: (dialog) => ShopGlassAlertDialog(
        title: Text((notice[language == 'en' ? 'titleEn' : 'titleVi'] ?? '').toString()),
        content: Text((notice[language == 'en' ? 'bodyEn' : 'bodyVi'] ?? '').toString()),
        actions: [TextButton(onPressed: () => Navigator.pop(dialog),
          child: Text(language == 'en' ? 'Close' : 'Đóng'))],
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final lang = Localizations.localeOf(context).languageCode;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: TAppbar(
        showBackArrow: true,
        title: const ShopText(
          'Notification',
          style: shopAppbarTitleStyle,
        ),
        actions: [
          Obx(() {
            final activity = AccountActivity.current;
            final hasUnread = (activity?.unread ?? 0) > 0;
            if (!hasUnread) return const SizedBox.shrink();
            return ShopGlassPillButton(
              onTap: () async {
                await activity?.markAllRead();
              },
              child: const ShopText(
                'Mark all as read',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            );
          }),
        ],
      ),
      body: ShopScrollUnderHeader(
        header: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
          child: ShopFilterTabs(
            tabs: [
              for (final (id, label) in _tabs)
                ShopFilterTab(
                  label: label,
                  count: 0,
                  selected: _selectedTab == id,
                  onTap: () => setState(() => _selectedTab = id),
                ),
            ],
          ),
        ),
        body: FutureBuilder<List<OrderModel>>(
          future: _orders,
          builder: (context, snapshot) {
            final orders = snapshot.data ?? const <OrderModel>[];
            final orderMap = {for (final o in orders) o.id: o};

            return Obx(() {
              final activity = AccountActivity.current;
              final allNotices = activity?.inbox.toList() ?? [];
              final filteredNotices = _selectedTab == 'all'
                  ? allNotices
                  : allNotices
                      .where((n) => (n['kind'] ?? 'promo').toString() == _selectedTab)
                      .toList();

              return ShopTabBody(
                index: _tabs.indexWhere((tab) => tab.$1 == _selectedTab),
                child: RefreshIndicator(
                  onRefresh: _reload,
                  color: const Color(0xFF173E32),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                    children: [
                      if (filteredNotices.isEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 32),
                          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
                          decoration: BoxDecoration(
                            color: dark ? const Color(0xFF14201B) : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: dark ? const Color(0xFF24362D) : const Color(0xFFE5EAE6),
                            ),
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: dark ? const Color(0xFF1B2B24) : const Color(0xFFF3F6F4),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  Iconsax.notification,
                                  size: 23,
                                  color: dark ? const Color(0xFFD5E5D8) : const Color(0xFF173E32),
                                ),
                              ),
                              const SizedBox(height: 16),
                              const ShopText(
                                'You’re all caught up.',
                                style: TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 6),
                              ShopText(
                                'Order updates will appear here.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      for (final notice in filteredNotices)
                        Builder(builder: (context) {
                          final kind = (notice['kind'] ?? 'promo').toString();
                          final targetId = (notice['targetId'] ?? '').toString();
                          final isRead = notice['read'] == true;
                          final meta = _metaForKind(kind);
                          final rawImage = (notice['imageUrl'] ?? '').toString().trim();
                          final matchedOrder =
                              (kind == 'order' || kind == 'review_reminder')
                                  ? orderMap[targetId]
                                  : null;
                          final imageUrl = rawImage.isNotEmpty
                              ? rawImage
                              : (matchedOrder != null && matchedOrder.items.isNotEmpty
                                  ? (matchedOrder.items.first.image ?? '')
                                  : '');
                          final title =
                              (lang == 'en' ? notice['titleEn'] : notice['titleVi'])?.toString() ??
                                  '';
                          final body =
                              (lang == 'en' ? notice['bodyEn'] : notice['bodyVi'])?.toString() ??
                                  '';
                          final createdAt = _parseTimestamp(notice['createdAt']);

                          return _notificationCard(
                            context: context,
                            dark: dark,
                            isRead: isRead,
                            imageUrl: imageUrl,
                            icon: meta.icon,
                            tagLabel: meta.label,
                            title: title,
                            body: body,
                            timestamp: createdAt != null
                                ? DateFormat('dd/MM · HH:mm').format(createdAt)
                                : '',
                            onTap: () => _openNotice(notice, orders, activity!),
                          );
                        }),
                    ],
                  ),
                ),
              );
            });
          },
        ),
      ),
    );
  }

  Widget _notificationCard({
    required BuildContext context,
    required bool dark,
    required bool isRead,
    required String imageUrl,
    required IconData icon,
    required String tagLabel,
    required String title,
    required String body,
    required String timestamp,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final accent = dark ? const Color(0xFFDDEABB) : const Color(0xFF173E32);
    final bgColor = isRead
        ? (dark ? const Color(0xFF14201B) : Colors.white)
        : (dark ? const Color(0xFF182A22) : const Color(0xFFF6FAF7));
    final borderColor = isRead
        ? (dark ? const Color(0xFF24362D) : const Color(0xFFE3EAE5))
        : (dark
            ? const Color(0xFFDDEABB).withValues(alpha: 0.30)
            : const Color(0xFF173E32).withValues(alpha: 0.26));
    final wellBg = isRead
        ? (dark ? const Color(0xFF1B2B24) : const Color(0xFFF2F6F3))
        : (dark ? const Color(0xFF1F362C) : const Color(0xFF173E32));
    final wellIconColor = isRead
        ? accent
        : (dark ? const Color(0xFFDDEABB) : const Color(0xFFDDEABB));

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
          boxShadow: dark
              ? null
              : const [
                  BoxShadow(
                    color: Color(0x060D241C),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!isRead)
                    Container(
                      width: 3.5,
                      color: accent,
                    ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (imageUrl.isNotEmpty)
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: dark
                                    ? const Color(0xFF1B2B24)
                                    : const Color(0xFFF2F6F3),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: dark
                                      ? const Color(0xFF283D33)
                                      : const Color(0xFFE3EAE5),
                                ),
                              ),
                              child: TRoundedImage(
                                imageUrl: imageUrl,
                                isNetworkImage: true,
                                width: 46,
                                height: 46,
                                borderRadius: 12,
                                padding: const EdgeInsets.all(4),
                              ),
                            )
                          else
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: wellBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(icon, size: 19, color: wellIconColor),
                            ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: dark
                                            ? const Color(0xFF1E3229)
                                            : const Color(0xFFEAF2ED),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: ShopText(
                                        tagLabel,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.2,
                                          color: accent,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    if (timestamp.isNotEmpty)
                                      Text(
                                        timestamp,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                          color:
                                              theme.colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: isRead
                                        ? FontWeight.w600
                                        : FontWeight.w700,
                                    height: 1.32,
                                    letterSpacing: -0.15,
                                  ),
                                ),
                                if (body.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    body,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      height: 1.38,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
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
          ),
        ),
      ),
    );
  }
}
