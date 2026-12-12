import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fashion_business_app/common/widgets/appbar/appbar.dart';
import 'package:fashion_business_app/common/widgets/dialogs/velora_confirm_dialog.dart';
import 'package:fashion_business_app/common/widgets/glass/shop_overlays.dart';
import 'package:fashion_business_app/common/widgets/images/rounded_image.dart';
import 'package:fashion_business_app/common/widgets/product/badges/shop_status_badge.dart';
import 'package:fashion_business_app/data/repositories/orders/orders_repository.dart';
import 'package:fashion_business_app/features/personalization/services/customer_benefits.dart';
import 'package:fashion_business_app/features/shop/models/cart_item_model.dart';
import 'package:fashion_business_app/features/shop/models/order_model.dart';
import 'package:fashion_business_app/features/shop/models/product_availability_helper.dart';
import 'package:fashion_business_app/features/shop/models/return_request_model.dart';
import 'package:fashion_business_app/features/shop/models/shipping_route_helper.dart';
import 'package:fashion_business_app/features/shop/screens/order/return_request_screen.dart';
import 'package:fashion_business_app/features/shop/screens/product_reviews/product_review.dart';
import 'package:fashion_business_app/features/shop/screens/support_chat/velora_support_chat_screen.dart';
import 'package:fashion_business_app/utils/constants/enums.dart';
import 'package:fashion_business_app/utils/localization/shop_locale.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class OrderDetail extends StatefulWidget {
  const OrderDetail({super.key, required this.order});
  final OrderModel order;
  @override
  State<OrderDetail> createState() => _OrderDetailState();
}

class _OrderDetailState extends State<OrderDetail> {
  bool _busy = false;
  late final Set<String> _reviewedProducts;
  bool get _hasUnreviewedProducts =>
      order.items.any((item) => !_reviewedProducts.contains(item.productId));
  String? _error;
  late final Map<int, Future<ProductAvailabilityResult>> _availabilityFutures;
  Stream<QuerySnapshot<Map<String, dynamic>>>? _orderReturnsStream;
  OrderModel get order => widget.order;

  @override
  void initState() {
    super.initState();
    _reviewedProducts = order.reviewedProductIds.toSet();
    _availabilityFutures = {
      for (var i = 0; i < order.items.length; i++)
        i: ProductAvailabilityHelper.checkCartItem(order.items[i]),
    };
    if (Firebase.apps.isNotEmpty) {
      _orderReturnsStream = FirebaseFirestore.instance
          .collection('ReturnRequests')
          .where('orderId', isEqualTo: order.id)
          .snapshots();
    }
    if (order.status == OrderStatus.cancelled &&
        order.paymentMethod == 'Demo bank') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _refund();
      });
    }
  }

  Future<void> _refund() async {
    try {
      await CustomerBenefits.instance.refund(order.id);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Demo refund pending. Reopen this order to retry.',
        );
      }
    }
  }

  Future<void> _update(OrderStatus next) async {
    final isCancel = next == OrderStatus.cancelled;
    final confirmed = await showVeloraConfirmDialog(
      context,
      title: isCancel ? 'Cancel Order' : 'Received Order',
      message: isCancel
          ? 'Are you sure you want to cancel this order?'
          : 'Did you actually received the order?',
      confirmLabel: 'Confirm',
      cancelLabel: 'Back',
      destructive: isCancel,
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await OrderRepository().updateCustomerStatus(order, next);
      if (mounted) setState(() => order.status = next);
      if (next == OrderStatus.cancelled && order.paymentMethod == 'Demo bank') {
        await _refund();
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Order status has changed. Refresh and try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openReviewItem(CartItemModel item) async {
    if (_reviewedProducts.contains(item.productId)) return;
    await Get.to(
      () => ProductReview(
        productId: item.productId,
        productTitle: item.title,
        purchaseOrderId: order.id,
      ),
    );
    try {
      final orders = await OrderRepository().fetchUserOrders();
      final updated = orders.where((entry) => entry.id == order.id).firstOrNull;
      if (updated != null && mounted) {
        setState(() => _reviewedProducts.addAll(updated.reviewedProductIds));
      }
    } catch (_) {}
  }

  void _openReviewPicker() {
    final pending = order.items
        .where((item) => !_reviewedProducts.contains(item.productId))
        .toList();
    if (pending.isEmpty) return;
    if (pending.length == 1) {
      _openReviewItem(pending.first);
      return;
    }
    showShopBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (sheet) {
        final isDark = Theme.of(sheet).brightness == Brightness.dark;
        final ink = isDark ? const Color(0xFFF2F6F3) : const Color(0xFF15201B);
        final muted =
            isDark ? const Color(0xFF9EB0A6) : const Color(0xFF5A6B62);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShopText(
                  'Choose a pair to review',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 12),
                for (final item in pending)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    leading: TRoundedImage(
                      imageUrl: item.image ?? '',
                      width: 52,
                      height: 52,
                      borderRadius: 8,
                      isNetworkImage: true,
                    ),
                    title: Text(
                      item.title,
                      softWrap: true,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: ink,
                      ),
                    ),
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: muted,
                    ),
                    onTap: () {
                      Navigator.pop(sheet);
                      _openReviewItem(item);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSingleStatusBadge(bool isEn) => ShopStatusBadge(
        label: order.orderStatusLabel(english: isEn),
        tone: switch (order.status) {
          OrderStatus.pending => ShopStatusTone.pending,
          OrderStatus.received => ShopStatusTone.success,
          OrderStatus.cancelled => ShopStatusTone.error,
          _ => ShopStatusTone.progress,
        },
      );

  BoxDecoration _cardDecoration(bool isDark) {
    final cardBg = isDark ? const Color(0xFF14201B) : Colors.white;
    final cardBorder =
        isDark ? const Color(0xFF24362D) : const Color(0xFFE5EAE6);
    return BoxDecoration(
      color: cardBg,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: cardBorder),
      boxShadow: isDark
          ? null
          : const [
              BoxShadow(
                color: Color(0x060F172A),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).languageCode;
    final isEn = locale == 'en';
    final subtotal = order.items.fold<double>(
      0,
      (acc, item) => acc + item.price * item.quantity,
    );
    final cancelled = order.status == OrderStatus.cancelled;
    final received = order.status == OrderStatus.received;
    final canCancel = order.status == OrderStatus.pending;
    final canReceive = order.status == OrderStatus.shipped;

    final cardBg = isDark ? const Color(0xFF14201B) : Colors.white;
    final cardBorder =
        isDark ? const Color(0xFF24362D) : const Color(0xFFE5EAE6);
    final dividerColor =
        isDark ? const Color(0xFF1F3028) : const Color(0xFFEDF1EE);
    final ink = isDark ? const Color(0xFFF2F6F3) : const Color(0xFF15201B);
    final muted = isDark ? const Color(0xFF9EB0A6) : const Color(0xFF5A6B62);
    final subtleFill =
        isDark ? const Color(0xFF192922) : const Color(0xFFF5F8F6);
    final accent = isDark ? const Color(0xFFD5E5D8) : const Color(0xFF173E32);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: TAppbar(
        showBackArrow: true,
        title: const ShopText(
          'Order details',
          style: shopAppbarTitleStyle,
        ),
        actions: [
          ShopGlassIconButton(
            tooltip: 'Chat trực tiếp với VELORA',
            onPressed: () => Get.to(
              () => VeloraSupportChatScreen(initialOrder: order),
            ),
            icon: Iconsax.message_text_1,
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: shopAppbarContentPadding(
          context,
          const EdgeInsets.fromLTRB(16, 12, 16, 24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. VELORA Deep Forest Status Banner + Connected 4-Step Timeline Card
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: _cardDecoration(isDark),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF0E2A21),
                          Color(0xFF173E32),
                          Color(0xFF1F5041),
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            spacing: 12,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                DateFormat('dd/MM/yyyy · HH:mm')
                                    .format(order.orderDate),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFDDEABB),
                                  fontFeatures: [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              _buildSingleStatusBadge(isEn),
                            ],
                          ),
                        ),
                        const SizedBox(height: 11),
                        Text(
                          order.customerOrderTitle(english: isEn),
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          order.orderStatusSubtitle(english: isEn),
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.white.withValues(alpha: 0.82),
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!cancelled) ...[
                          _buildOrderTimeline(order.status, isEn, isDark),
                          if (order.status == OrderStatus.processing ||
                              order.status == OrderStatus.shipped) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: subtleFill,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: dividerColor),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 1),
                                    child: Icon(
                                      Iconsax.shield_tick,
                                      size: 15,
                                      color: accent,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      isEn
                                          ? 'Order is already being packed/shipped and cannot be cancelled. After delivery, you can request a Return or Exchange within 7 days.'
                                          : 'Đơn đã đóng gói / bàn giao vận chuyển nên không thể hủy. Sau khi nhận hàng, bạn được hỗ trợ Đổi / Trả trong 7 ngày.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        height: 1.45,
                                        color: muted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                        ],
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => Get.to(
                              () =>
                                  VeloraSupportChatScreen(initialOrder: order),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: accent,
                              side: BorderSide(
                                color: isDark
                                    ? const Color(0xFF355043)
                                    : const Color(0xFFBAC8BF),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(Iconsax.message_text_1, size: 16),
                            label: Text(
                              isEn
                                  ? 'Contact VELORA Support'
                                  : 'Liên hệ CSKH về đơn hàng này',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),
            VeloraOrderTrackingMap(
              status: order.status,
              address: order.address,
              orderDate: order.orderDate,
              deliveryDate: order.deliveryDate,
            ),

            // 2. Products Section Card
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: _cardDecoration(isDark),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShopText(
                    'Your pairs',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < order.items.length; i++) ...[
                    if (i > 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Divider(height: 1, color: dividerColor),
                      ),
                    Builder(builder: (context) {
                      final item = order.items[i];
                      return FutureBuilder<ProductAvailabilityResult>(
                        future: _availabilityFutures[i],
                        builder: (context, availSnap) {
                          final unavailable =
                              availSnap.data?.isUnavailable == true;
                          final varText =
                              (item.selectedVariation?.entries ?? const [])
                                  .map((e) => '${e.key}: ${e.value}')
                                  .join(' · ');
                          final daysLeft = returnWindowDaysLeft(order);
                          final returnEligible = daysLeft >= 0;

                          return InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => ProductAvailabilityHelper
                                .openProductDetailFromCartItem(context, item),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: subtleFill,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: dividerColor),
                                      ),
                                      child: TRoundedImage(
                                        imageUrl: item.image ?? '',
                                        width: 68,
                                        height: 68,
                                        borderRadius: 10,
                                        isNetworkImage: true,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.title,
                                            softWrap: true,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14.5,
                                              height: 1.35,
                                              color: ink,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            varText.isNotEmpty
                                                ? '$varText · x${item.quantity}'
                                                : 'x${item.quantity}',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              height: 1.4,
                                              color: muted,
                                            ),
                                          ),
                                          if (unavailable) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              isEn
                                                  ? 'Currently discontinued'
                                                  : 'Hiện đã ngừng bán',
                                              style: TextStyle(
                                                fontSize: 12,
                                                height: 1.35,
                                                fontWeight: FontWeight.w600,
                                                color: muted,
                                              ),
                                            ),
                                          ],
                                          const SizedBox(height: 6),
                                          Text(
                                            formatShopMoney(
                                              item.price * item.quantity,
                                              language: locale,
                                            ),
                                            style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                              color: ink,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                if (received) ...[
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      if (!unavailable)
                                        _neutralActionBtn(
                                          label: isEn ? 'Buy again' : 'Mua lại',
                                          isDark: isDark,
                                          onTap: () => ProductAvailabilityHelper
                                              .buyAgainFromCartItem(
                                            context,
                                            item,
                                          ),
                                        ),
                                      _neutralActionBtn(
                                        label: returnEligible
                                            ? (isEn
                                                ? 'Return / Exchange (${daysLeft}d)'
                                                : 'Đổi / Trả (còn $daysLeft ngày)')
                                            : (isEn
                                                ? 'Return expired'
                                                : 'Quá hạn đổi trả'),
                                        isDark: isDark,
                                        onTap: returnEligible
                                            ? () => openReturnRequestComposer(
                                                  context,
                                                  order: order,
                                                  item: item,
                                                )
                                            : null,
                                      ),
                                      if (!unavailable)
                                        _neutralActionBtn(
                                          label: isEn
                                              ? (_reviewedProducts.contains(
                                                  item.productId,
                                                )
                                                  ? 'Reviewed'
                                                  : 'Review')
                                              : (_reviewedProducts.contains(
                                                  item.productId,
                                                )
                                                  ? 'Đã đánh giá'
                                                  : 'Đánh giá'),
                                          isDark: isDark,
                                          onTap: _reviewedProducts.contains(
                                            item.productId,
                                          )
                                              ? null
                                              : () => _openReviewItem(item),
                                        ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      );
                    }),
                  ],
                ],
              ),
            ),

            // 3. Return / Exchange requests for this order (if any)
            if (_orderReturnsStream != null)
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _orderReturnsStream,
                builder: (context, retSnap) {
                  final reqs = (retSnap.data?.docs ?? const [])
                      .map(ReturnRequestModel.fromSnapshot)
                      .toList();
                  if (reqs.isEmpty) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 4,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  isEn
                                      ? 'Return & Exchange (${reqs.length})'
                                      : 'Yêu cầu Đổi / Trả (${reqs.length})',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: ink,
                                  ),
                                ),
                              ),
                              TextButton(
                                style: TextButton.styleFrom(
                                  foregroundColor: accent,
                                  minimumSize: Size.zero,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: () => Get.to(
                                  () => const MyReturnRequestsScreen(),
                                ),
                                child: Text(
                                  isEn ? 'View all' : 'Xem tất cả',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        for (final r in reqs)
                          ReturnRequestTrackingCard(request: r),
                      ],
                    ),
                  );
                },
              ),

            // 4. Shipping Address & Receipt Summary Card
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: _cardDecoration(isDark),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShopText(
                    'Shipping Address',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (order.address != null) ...[
                    Text(
                      '${order.address!.name} · ${order.address!.phoneNumber}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                        color: ink,
                        fontFeatures: const [
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order.address!.toString(),
                      style: TextStyle(
                        fontSize: 13,
                        color: muted,
                        height: 1.45,
                      ),
                    ),
                  ] else
                    ShopText(
                      'Address unavailable',
                      style: TextStyle(color: muted, fontSize: 13),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Divider(height: 1, color: dividerColor),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ShopText(
                        'Payment Method',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: muted,
                        ),
                      ),
                      Flexible(
                        child: ShopText(
                          order.paymentMethod,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Divider(height: 1, color: dividerColor),
                  ),
                  _amount('Subtotal', subtotal, locale, ink: ink, muted: muted),
                  const SizedBox(height: 10),
                  _amount(
                    'Fees and adjustments',
                    order.totalAmount + order.discountAmount - subtotal,
                    locale,
                    ink: ink,
                    muted: muted,
                  ),
                  if (order.discountAmount > 0) ...[
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            order.couponCode.trim().isNotEmpty
                                ? (isEn
                                    ? 'Discount (${order.couponCode.trim().toUpperCase()})'
                                    : 'Mã giảm giá (${order.couponCode.trim().toUpperCase()})')
                                : (isEn ? 'Discount' : 'Giảm giá'),
                            style: TextStyle(
                              fontSize: 13.5,
                              color: muted,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          formatShopMoney(
                            -order.discountAmount,
                            language: locale,
                          ),
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: accent,
                            fontFeatures: const [
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Divider(height: 1, color: cardBorder),
                  ),
                  _amount(
                    'Order total',
                    order.totalAmount,
                    locale,
                    ink: ink,
                    muted: muted,
                    total: true,
                  ),
                ],
              ),
            ),

            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: ShopText(
                  _error!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar:
          (!canCancel && !canReceive && !(received && _hasUnreviewedProducts))
              ? null
              : SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      border: Border(
                        top: BorderSide(color: cardBorder),
                      ),
                    ),
                    child: received
                        ? FilledButton(
                            onPressed: _hasUnreviewedProducts
                                ? _openReviewPicker
                                : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF173E32),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                              elevation: 0,
                            ),
                            child: const ShopText(
                              'Review product',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          )
                        : canReceive
                            ? FilledButton(
                                onPressed: _busy
                                    ? null
                                    : () => _update(OrderStatus.received),
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF173E32),
                                  foregroundColor: Colors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  elevation: 0,
                                ),
                                child: ShopText(
                                  _busy
                                      ? 'Saving changes...'
                                      : 'Received Order',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              )
                            : OutlinedButton(
                                onPressed: _busy
                                    ? null
                                    : () => _update(OrderStatus.cancelled),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: isDark
                                      ? const Color(0xFFFCA5A5)
                                      : const Color(0xFFB42318),
                                  side: BorderSide(
                                    color: isDark
                                        ? const Color(0xFF7F1D1D)
                                        : const Color(0xFFFDA29B),
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                ),
                                child: ShopText(
                                  _busy ? 'Saving changes...' : 'Cancel Order',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                  ),
                ),
    );
  }

  Widget _neutralActionBtn({
    required String label,
    required bool isDark,
    VoidCallback? onTap,
  }) {
    final activeText =
        isDark ? const Color(0xFFF2F6F3) : const Color(0xFF173E32);
    final disabledText =
        isDark ? const Color(0xFF5D7066) : const Color(0xFF94A39B);
    final activeBorder =
        isDark ? const Color(0xFF355043) : const Color(0xFFBAC8BF);
    final disabledBorder =
        isDark ? const Color(0xFF23342C) : const Color(0xFFE3EAE5);

    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: activeText,
        disabledForegroundColor: disabledText,
        side: BorderSide(
          color: onTap != null ? activeBorder : disabledBorder,
        ),
        minimumSize: const Size(0, 34),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildOrderTimeline(OrderStatus status, bool isEn, bool isDark) {
    final step = switch (status) {
      OrderStatus.pending => 1,
      OrderStatus.processing => 2,
      OrderStatus.shipped => 3,
      OrderStatus.received => 4,
      OrderStatus.cancelled => 0,
    };
    final labels = isEn
        ? ['Confirmed', 'Packing', 'Shipping', 'Delivered']
        : ['Xác nhận', 'Đóng gói', 'Đang giao', 'Đã nhận'];

    final activeColor =
        isDark ? const Color(0xFFD5E5D8) : const Color(0xFF173E32);
    final checkColor = isDark ? const Color(0xFF10251D) : Colors.white;
    final inactiveTrack =
        isDark ? const Color(0xFF25382F) : const Color(0xFFE2E9E4);
    final inactiveBorder =
        isDark ? const Color(0xFF334B40) : const Color(0xFFCBD6CE);
    final circleBg = isDark ? const Color(0xFF14201B) : Colors.white;
    final inactiveLabel =
        isDark ? const Color(0xFF7B8F84) : const Color(0xFF83948A);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(4, (idx) {
        final active = (idx + 1) <= step;
        final current = (idx + 1) == step;
        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 2,
                      color: idx == 0
                          ? Colors.transparent
                          : (active ? activeColor : inactiveTrack),
                    ),
                  ),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: active ? activeColor : circleBg,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: active ? activeColor : inactiveBorder,
                        width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: active
                        ? Icon(
                            Icons.check_rounded,
                            size: 13.5,
                            color: checkColor,
                          )
                        : Text(
                            '${idx + 1}',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: inactiveLabel,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                  ),
                  Expanded(
                    child: Container(
                      height: 2,
                      color: idx == 3
                          ? Colors.transparent
                          : ((idx + 2) <= step ? activeColor : inactiveTrack),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                labels[idx],
                textAlign: TextAlign.center,
                softWrap: true,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: current ? FontWeight.w700 : FontWeight.w500,
                  color: active ? activeColor : inactiveLabel,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _amount(
    String label,
    double amount,
    String locale, {
    required Color ink,
    required Color muted,
    bool total = false,
  }) =>
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: ShopText(
              label,
              style: TextStyle(
                fontSize: total ? 15 : 13.5,
                fontWeight: total ? FontWeight.w700 : FontWeight.w400,
                color: total ? ink : muted,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            formatShopMoney(amount, language: locale),
            style: TextStyle(
              fontWeight: total ? FontWeight.w700 : FontWeight.w600,
              fontSize: total ? 17.5 : 13.5,
              color: ink,
              fontFeatures: const [
                FontFeature.tabularFigures(),
              ],
            ),
          ),
        ],
      );
}
