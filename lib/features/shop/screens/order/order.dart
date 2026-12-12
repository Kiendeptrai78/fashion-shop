import 'package:fashion_business_app/common/widgets/appbar/appbar.dart';
import 'package:fashion_business_app/common/widgets/images/rounded_image.dart';
import 'package:fashion_business_app/common/widgets/product/badges/shop_status_badge.dart';
import 'package:fashion_business_app/common/widgets/tabs/shop_filter_tab.dart';
import 'package:fashion_business_app/common/widgets/tabs/shop_tab_body.dart';
import 'package:fashion_business_app/data/repositories/orders/orders_repository.dart';
import 'package:fashion_business_app/features/personalization/services/account_activity.dart';
import 'package:fashion_business_app/features/shop/models/order_model.dart';
import 'package:fashion_business_app/features/shop/models/product_availability_helper.dart';
import 'package:fashion_business_app/features/shop/models/shipping_route_helper.dart';
import 'package:fashion_business_app/features/shop/screens/order/order_detail.dart';
import 'package:fashion_business_app/features/shop/screens/product_reviews/product_review.dart';
import 'package:fashion_business_app/utils/constants/colors.dart';
import 'package:fashion_business_app/utils/constants/enums.dart';
import 'package:fashion_business_app/utils/localization/shop_locale.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key, this.loadOrders, this.initialFilter = 0});
  final Future<List<OrderModel>> Function()? loadOrders;
  final int initialFilter;
  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  late Future<List<OrderModel>> _orders;
  late int _filter = widget.initialFilter;

  static const _tabs = [
    'All orders',
    'Pending',
    'Processing',
    'On the way',
    'Received',
    'Cancelled',
  ];

  @override
  void initState() {
    super.initState();
    _orders = widget.loadOrders?.call() ?? OrderRepository().fetchUserOrders();
  }

  Future<void> _reload() async {
    final request =
        widget.loadOrders?.call() ?? OrderRepository().fetchUserOrders();
    setState(() {
      _orders = request;
    });
    try {
      await request;
    } catch (_) {}
  }

  bool _matches(OrderModel order) => switch (_filter) {
        1 => order.status == OrderStatus.pending,
        2 => order.status == OrderStatus.processing,
        3 => order.status == OrderStatus.shipped,
        4 => order.status == OrderStatus.received,
        5 => order.status == OrderStatus.cancelled,
        _ => true,
      };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF14201B) : Colors.white;
    final cardBorder =
        isDark ? const Color(0xFF24362D) : const Color(0xFFE5EAE6);
    final ink = isDark ? const Color(0xFFF2F6F3) : const Color(0xFF15201B);
    final muted = isDark ? const Color(0xFF9EB0A6) : const Color(0xFF5A6B62);
    final wellBg = isDark ? const Color(0xFF1C2C25) : const Color(0xFFF3F6F4);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: const TAppbar(
        showBackArrow: true,
        title: ShopText(
          'My Orders',
          style: shopAppbarTitleStyle,
        ),
      ),
      body: ShopScrollUnderHeader(
        header: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Builder(builder: (_) {
                final activity = AccountActivity.current;
                Widget bar() => ShopFilterTabs(
                      tabs: List.generate(_tabs.length, (index) {
                        final count = activity == null
                            ? 0
                            : switch (index) {
                                1 => activity.counts['pending'] ?? 0,
                                2 => activity.counts['processing'] ?? 0,
                                3 => activity.counts['shipped'] ?? 0,
                                4 => activity.counts['received'] ?? 0,
                                5 => activity.counts['cancelled'] ?? 0,
                                _ => activity.orderCount,
                              };
                        return ShopFilterTab(
                          label: _tabs[index],
                          count: count,
                          selected: _filter == index,
                          onTap: () => setState(() => _filter = index),
                        );
                      }),
                    );
                return activity == null ? bar() : Obx(bar);
              }),
            ),
          ],
        ),
        body: FutureBuilder<List<OrderModel>>(
          future: _orders,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: TColors.primaryColor,
                ),
              );
            }
            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ShopText(
                      'Couldn’t load orders.',
                      style: TextStyle(color: ink, fontWeight: FontWeight.w600),
                    ),
                    TextButton(
                      onPressed: _reload,
                      child: const ShopText('Try again'),
                    ),
                  ],
                ),
              );
            }
            final orders = (snapshot.data ?? []).where(_matches).toList()
              ..sort((a, b) => b.orderDate.compareTo(a.orderDate));

            return ShopTabBody(
              index: _filter,
              child: RefreshIndicator(
                onRefresh: _reload,
                color: TColors.primaryColor,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                  children: [
                    if (orders.isEmpty)
                      Container(
                        margin: const EdgeInsets.only(top: 24),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 38,
                        ),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: cardBorder),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: wellBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Iconsax.bag_2,
                                size: 22,
                                color: ink,
                              ),
                            ),
                            const SizedBox(height: 14),
                            ShopText(
                              'No orders here yet.',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ShopText(
                              'Your purchases will appear here.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.5,
                                height: 1.5,
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    for (final order in orders) _orderCard(order, isDark),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSingleStatusBadge(OrderModel order, bool isEn) => ShopStatusBadge(
        label: order.orderStatusLabel(english: isEn),
        tone: switch (order.status) {
          OrderStatus.pending => ShopStatusTone.pending,
          OrderStatus.received => ShopStatusTone.success,
          OrderStatus.cancelled => ShopStatusTone.error,
          _ => ShopStatusTone.progress,
        },
      );

  Widget _orderCard(OrderModel order, bool isDark) {
    final locale = Localizations.localeOf(context).languageCode;
    final isEn = locale == 'en';
    final isReceived = order.status == OrderStatus.received;
    final isCancelled = order.status == OrderStatus.cancelled;
    final totalQty = order.items.fold<int>(0, (s, e) => s + e.quantity);
    final eta = ShippingRouteHelper.estimateForAddress(order.address);

    final cardBg = isDark ? const Color(0xFF14201B) : Colors.white;
    final cardBorder =
        isDark ? const Color(0xFF24362D) : const Color(0xFFE5EAE6);
    final dividerColor =
        isDark ? const Color(0xFF1F3028) : const Color(0xFFEDF1EE);
    final ink = isDark ? const Color(0xFFF2F6F3) : const Color(0xFF15201B);
    final muted = isDark ? const Color(0xFF9EB0A6) : const Color(0xFF5A6B62);
    final thumbBg = isDark ? const Color(0xFF1B2B24) : const Color(0xFFF4F6F4);
    final stripBg = isDark ? const Color(0xFF192922) : const Color(0xFFF4F8F5);
    final headerBg = isDark ? const Color(0xFF182922) : const Color(0xFFF3F7F4);
    final accent = isDark ? const Color(0xFFDDEABB) : const Color(0xFF173E32);
    final shortId = order.id.length > 12
        ? order.id.substring(order.id.length - 8)
        : order.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder),
        boxShadow: isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x080D241C),
                  blurRadius: 12,
                  offset: Offset(0, 3),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            await Get.to(() => OrderDetail(order: order));
            if (mounted) _reload();
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Branded Tinted Card Header Strip
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                color: headerBg,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: const Color(0xFF173E32),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: const Icon(
                            Iconsax.bag_2,
                            size: 13.5,
                            color: Color(0xFFDDEABB),
                          ),
                        ),
                        const SizedBox(width: 9),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${isEn ? 'Order' : 'Đơn'} #$shortId',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.1,
                                  color: ink,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 1.5),
                              Text(
                                DateFormat('dd/MM/yyyy · HH:mm')
                                    .format(order.orderDate),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: muted,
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
                    _buildSingleStatusBadge(order, isEn),
                  ],
                ),
              ),
              Divider(height: 1, color: dividerColor),

              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                for (final item in order.items.take(2))
                  FutureBuilder<ProductAvailabilityResult>(
                    future: ProductAvailabilityHelper.checkCartItem(item),
                    builder: (context, availSnap) {
                      final unavailable = availSnap.data?.isUnavailable == true;
                      final variationText =
                          (item.selectedVariation?.entries ?? const [])
                              .map((e) => '${e.key}: ${e.value}')
                              .join(' · ');
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: thumbBg,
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
                                crossAxisAlignment: CrossAxisAlignment.start,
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
                                    variationText.isNotEmpty
                                        ? '$variationText · x${item.quantity}'
                                        : 'x${item.quantity}',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      height: 1.4,
                                      fontWeight: FontWeight.w500,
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
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              formatShopMoney(
                                item.price * item.quantity,
                                language: locale,
                              ),
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: ink,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                if (order.items.length > 2)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      isEn
                          ? '+ ${order.items.length - 2} more item(s)'
                          : 'Xem thêm ${order.items.length - 2} sản phẩm khác',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: muted,
                      ),
                    ),
                  ),

                if (!isCancelled && !isReceived)
                  Container(
                    margin: const EdgeInsets.only(bottom: 11),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: stripBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: dividerColor),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Icon(
                            Iconsax.truck_fast,
                            size: 15,
                            color: accent,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isEn
                                ? 'Estimated delivery to ${eta.destinationCity}: ${eta.minDays}–${eta.maxDays} days'
                                : 'Dự kiến giao đến ${eta.destinationCity}: ${eta.minDays}–${eta.maxDays} ngày',
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.4,
                              color: muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                Divider(height: 1, color: dividerColor),
                const SizedBox(height: 10),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEn ? '$totalQty item(s)' : '$totalQty sản phẩm',
                            style: TextStyle(fontSize: 12.5, color: muted),
                          ),
                          if (order.discountAmount > 0 &&
                              order.couponCode.trim().isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              '${isEn ? 'Voucher' : 'Mã ưu đãi'}: ${order.couponCode.trim().toUpperCase()}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.35,
                                fontWeight: FontWeight.w600,
                                color: accent,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          isEn ? 'Order total' : 'Thành tiền',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: muted,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          formatShopMoney(order.totalAmount, language: locale),
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16.5,
                            color: accent,
                            fontFeatures: const [
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                if (isReceived && order.items.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: () => ProductAvailabilityHelper
                            .buyAgainFromCartItem(context, order.items.first),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: accent,
                          side: BorderSide(
                            color: isDark
                                ? const Color(0xFF395448)
                                : const Color(0xFFBAC8BF),
                          ),
                          minimumSize: const Size(0, 38),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                        child: Text(
                          isEn ? 'Buy again' : 'Mua lại',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (order.hasUnreviewedProducts)
                        FilledButton(
                          onPressed: () async {
                            if (order.items.length == 1) {
                              final item = order.items.first;
                              await Get.to(
                                () => ProductReview(
                                  productId: item.productId,
                                  productTitle: item.title,
                                  purchaseOrderId: order.id,
                                ),
                              );
                            } else {
                              await Get.to(() => OrderDetail(order: order));
                            }
                            if (mounted) _reload();
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF173E32),
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 38),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                            elevation: 0,
                          ),
                          child: const ShopText(
                            'Review product',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
            ],
          ),
        ),
      ),
    );
  }
}
