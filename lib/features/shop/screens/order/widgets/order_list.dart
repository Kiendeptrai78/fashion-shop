import 'package:fashion_business_app/common/widgets/loaders/animation_loader.dart';
import 'package:fashion_business_app/common/widgets/product/badges/shop_status_badge.dart';
import 'package:fashion_business_app/features/shop/controllers/product/order_controller.dart';
import 'package:fashion_business_app/features/shop/models/order_model.dart';
import 'package:fashion_business_app/features/shop/screens/order/order_detail.dart';
import 'package:fashion_business_app/navigation_menu.dart';
import 'package:fashion_business_app/utils/constants/enums.dart';
import 'package:fashion_business_app/utils/constants/image_strings.dart';
import 'package:fashion_business_app/utils/helpers/cloud_helper_function.dart';
import 'package:fashion_business_app/utils/localization/shop_locale.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class TOrderListItem extends StatelessWidget {
  const TOrderListItem({super.key});

  Widget _statusBadge(OrderModel order, bool isEn) => ShopStatusBadge(
        label: order.orderStatusLabel(english: isEn),
        tone: switch (order.status) {
          OrderStatus.pending => ShopStatusTone.pending,
          OrderStatus.received => ShopStatusTone.success,
          OrderStatus.cancelled => ShopStatusTone.error,
          _ => ShopStatusTone.progress,
        },
      );

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OrderController());
    final lang = Localizations.localeOf(context).languageCode;
    final isEn = lang == 'en';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF14201B) : Colors.white;
    final cardBorder =
        isDark ? const Color(0xFF24362D) : const Color(0xFFE5EAE6);
    final ink = isDark ? const Color(0xFFF2F6F3) : const Color(0xFF15201B);
    final muted = isDark ? const Color(0xFF9EB0A6) : const Color(0xFF5A6B62);

    return FutureBuilder(
      future: controller.fetUserOrders(),
      builder: (_, snapshot) {
        final emptyWidget = TAnimationLoaderWidget(
          text: 'Whoop! No Order Yet!',
          animation: TImages.masterCard,
          showAction: true,
          actionText: 'Let\'s fill it',
          onActionPressed: () => Get.off(() => const NavigationMenu()),
        );

        final response = TCloudHelperFunctions.checkMultiRecordState(
          snapshot: snapshot,
          nothingFound: emptyWidget,
        );
        if (response != null) return response;

        final orders = snapshot.data!;
        return ListView.separated(
          shrinkWrap: true,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemCount: orders.length,
          itemBuilder: (_, index) {
            final order = orders[index];
            return Container(
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: cardBorder),
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Get.to(() => OrderDetail(order: order)),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ShopText(
                              order.formattedOrderDate,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: muted,
                                fontWeight: FontWeight.w500,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const Spacer(),
                            _statusBadge(order, isEn),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          order.itemsSummary(english: isEn),
                          softWrap: true,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                order.discountAmount > 0 &&
                                        order.couponCode.trim().isNotEmpty
                                    ? '${order.formattedDeliveryDate} · Mã ${order.couponCode.trim().toUpperCase()}'
                                    : order.formattedDeliveryDate,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: muted,
                                ),
                              ),
                            ),
                            Text(
                              formatShopMoney(
                                order.totalAmount,
                                language: lang,
                              ),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: ink,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Iconsax.arrow_right_34,
                              size: 16,
                              color: muted,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
