import 'package:fashion_business_app/features/shop/models/shipping_route_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:fashion_business_app/features/personalization/controllers/address_controller.dart';
import 'package:fashion_business_app/features/personalization/models/address_model.dart';
import 'package:fashion_business_app/utils/localization/shop_locale.dart';

class TSingleAddress extends StatelessWidget {
  const TSingleAddress({
    super.key,
    required this.address,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final AddressModel address;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  String _formattedDisplayAddress() {
    final parts = <String>[];
    for (final raw in [address.street, address.state, address.city]) {
      final clean = raw.trim();
      if (clean.isNotEmpty &&
          !parts.any((p) => p.toLowerCase() == clean.toLowerCase())) {
        parts.add(clean);
      }
    }
    return parts.isNotEmpty ? parts.join(', ') : address.toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final eta = ShippingRouteHelper.estimateForAddress(address);

    return Obx(() {
      final selected =
          AddressController.instance.selectedAddress.value.id == address.id;
      final borderColor = selected
          ? (dark ? const Color(0xFFD5E5D8) : const Color(0xFF173E32))
          : (dark ? const Color(0xFF24362D) : const Color(0xFFE5EAE6));
      final subtleBg = dark ? const Color(0xFF1B2B24) : const Color(0xFFF3F6F4);
      final accent = dark ? const Color(0xFFD5E5D8) : const Color(0xFF173E32);

      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: dark ? const Color(0xFF14201B) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              width: selected ? 1.5 : 1,
              color: borderColor,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: selected ? const Color(0xFF173E32) : subtleBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Iconsax.location,
                          size: 18,
                          color: selected
                              ? const Color(0xFFDDEABB)
                              : accent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  address.name,
                                  softWrap: true,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (selected)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF173E32),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      isEn ? 'Default' : 'Mặc định',
                                      style: const TextStyle(
                                        color: Color(0xFFDDEABB),
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              address.phoneNumber,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                fontFeatures: const [FontFeature.tabularFigures()],
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (selected)
                        Icon(
                          Icons.check_circle_rounded,
                          color: accent,
                          size: 20,
                        ),
                    ],
                  ),
                  const SizedBox(height: 11),
                  Text(
                    _formattedDisplayAddress(),
                    softWrap: true,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 13.5,
                      height: 1.45,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Unified monochrome/forest ETA strip (no clashing sky-blue)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: subtleBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Iconsax.truck_fast,
                          size: 14,
                          color: accent,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            isEn
                                ? 'From Hanoi Hub · ~${eta.distanceKm} km · ${eta.minDays}–${eta.maxDays} days'
                                : 'Từ Kho Hà Nội · ~${eta.distanceKm} km · Giao ${eta.minDays}–${eta.maxDays} ngày',
                            softWrap: true,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [FontFeature.tabularFigures()],
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Divider(height: 1, color: dark ? const Color(0xFF213129) : const Color(0xFFEEF2EF)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ShopText(
                          selected
                              ? 'Default delivery address'
                              : 'Use this address',
                          softWrap: true,
                          style: TextStyle(
                            color: selected
                                ? accent
                                : theme.colorScheme.onSurfaceVariant,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (onEdit != null)
                        TextButton.icon(
                          onPressed: onEdit,
                          style: TextButton.styleFrom(
                            foregroundColor: accent,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: const Icon(Iconsax.edit_2, size: 14),
                          label: Text(
                            isEn ? 'Edit' : 'Sửa',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      if (onDelete != null) ...[
                        const SizedBox(width: 4),
                        TextButton.icon(
                          onPressed: onDelete,
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFFB91C1C),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: const Icon(Iconsax.trash, size: 14),
                          label: Text(
                            isEn ? 'Delete' : 'Xóa',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
