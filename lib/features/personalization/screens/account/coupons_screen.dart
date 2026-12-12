import 'package:fashion_business_app/common/widgets/tabs/shop_filter_tab.dart';
import 'package:fashion_business_app/common/widgets/tabs/shop_tab_body.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fashion_business_app/common/widgets/appbar/appbar.dart';
import 'package:fashion_business_app/features/personalization/services/customer_benefits.dart';
import 'package:fashion_business_app/features/shop/controllers/product/cart_controller.dart';
import 'package:fashion_business_app/features/shop/models/product_model.dart';
import 'package:fashion_business_app/features/shop/screens/cart/cart_screen.dart';
import 'package:fashion_business_app/features/shop/screens/product_details/product_details.dart';
import 'package:fashion_business_app/utils/localization/shop_locale.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class CouponsScreen extends StatefulWidget {
  const CouponsScreen({
    super.key,
    this.subtotal,
    this.initialCouponCode,
    this.currentlyAppliedCode,
    this.currentlyAppliedProductCode,
    this.currentlyAppliedShippingCode,
    this.focusShippingFirst = false,
  });

  final double? subtotal;
  final String? initialCouponCode;
  final String? currentlyAppliedCode;
  final String? currentlyAppliedProductCode;
  final String? currentlyAppliedShippingCode;
  final bool focusShippingFirst;

  @override
  State<CouponsScreen> createState() => _CouponsScreenState();
}

class _CouponsScreenState extends State<CouponsScreen> {
  static const _brand = Color(0xFF173E32);
  static const _brandSoft = Color(0xFFEDF3EF);
  static const _ink = Color(0xFF15201B);
  static const _muted = Color(0xFF5A6B62);
  static const _border = Color(0xFFE4EAE5);

  final _benefits = CustomerBenefits.instance;
  final _codeInput = TextEditingController();
  int _tab = 0;
  String? _selectedProductCouponId;
  bool _productCouponCleared = false;
  bool _shippingCouponCleared = false;
  String? _inputMessage;
  bool _inputError = false;
  Future<List<ProductModel>>? _productsFuture;

  double? get _effectiveSubtotal {
    if (widget.subtotal != null) return widget.subtotal;
    if (Get.isRegistered<CartController>()) {
      final cartTotal = CartController.instance.totalCartPrice.value;
      if (cartTotal > 0) return cartTotal;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _selectedProductCouponId =
        (widget.currentlyAppliedProductCode?.trim().isNotEmpty == true)
            ? widget.currentlyAppliedProductCode!.trim()
            : (widget.currentlyAppliedCode?.trim().isNotEmpty == true
                ? widget.currentlyAppliedCode!.trim()
                : (widget.initialCouponCode?.trim().isNotEmpty == true
                    ? widget.initialCouponCode!.trim()
                    : _benefits.selectedProductCoupon.value?.id));
    _benefits.initialize().then((_) {
      _benefits.markCouponsSeen();
      if (!mounted) return;
      if (_selectedProductCouponId == null) {
        final best = _benefits.bestProductCouponFor(_effectiveSubtotal);
        if (best != null) {
          setState(() => _selectedProductCouponId = best.id);
        }
      }
    });
    if (widget.subtotal == null && Firebase.apps.isNotEmpty) {
      _productsFuture = _loadEligibleProducts();
    }
  }

  @override
  void dispose() {
    _codeInput.dispose();
    super.dispose();
  }

  Future<List<ProductModel>> _loadEligibleProducts() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('Products')
          .limit(36)
          .get();
      final list = snap.docs.map(ProductModel.fromSnapshot).toList();
      list.sort((a, b) {
        final aSale = a.salePrice > 0 && a.salePrice < a.price;
        final bSale = b.salePrice > 0 && b.salePrice < b.price;
        if (aSale != bSale) return aSale ? -1 : 1;
        if (a.isFeatured != b.isFeatured) return a.isFeatured ? -1 : 1;
        return a.title.compareTo(b.title);
      });
      return list;
    } catch (_) {
      return [];
    }
  }

  double _priceAfterCoupon(ProductModel p, ShopCoupon? coupon) {
    final base =
        (p.salePrice > 0 && p.salePrice < p.price) ? p.salePrice : p.price;
    if (coupon == null || coupon.shipping || coupon.percent <= 0) return base;
    final rawDiscount = base * (coupon.percent / 100.0);
    final capped = coupon.maxUsd > 0 && rawDiscount > coupon.maxUsd
        ? coupon.maxUsd
        : rawDiscount;
    return (base - capped).clamp(0.0, base);
  }

  void _applyTypedCode(String language) {
    final isEn = language == 'en';
    final raw = _codeInput.text.trim().toUpperCase();
    if (raw.isEmpty) {
      setState(() {
        _inputError = true;
        _inputMessage = isEn
            ? 'Please enter a voucher code.'
            : 'Vui lòng nhập mã giảm giá.';
      });
      return;
    }
    FocusScope.of(context).unfocus();

    final matchAny = _benefits.coupons.firstWhereOrNull(
      (c) => c.id.trim().toUpperCase() == raw,
    );
    if (matchAny == null) {
      setState(() {
        _inputError = true;
        _inputMessage = isEn
            ? 'Code "$raw" is invalid or not available for your account.'
            : 'Mã "$raw" không tồn tại hoặc không áp dụng cho tài khoản của bạn.';
      });
      return;
    }
    if (_benefits.used.contains(matchAny.id)) {
      setState(() {
        _inputError = true;
        _inputMessage = isEn
            ? 'Code "$raw" has already been used.'
            : 'Mã "$raw" đã được sử dụng trước đó.';
      });
      return;
    }
    if (!_benefits.now().isBefore(matchAny.expires)) {
      setState(() {
        _inputError = true;
        _inputMessage =
            isEn ? 'Code "$raw" has expired.' : 'Mã "$raw" đã hết hạn.';
      });
      return;
    }

    if (widget.subtotal != null) {
      if (!_benefits.eligible(matchAny, widget.subtotal!)) {
        final missing =
            (matchAny.minUsd - widget.subtotal!).clamp(0, double.infinity);
        setState(() {
          _inputError = true;
          _inputMessage = isEn
              ? 'Add ${formatShopMoney(missing, language: language)} more to use "$raw".'
              : 'Mua thêm ${formatShopMoney(missing, language: language)} để áp dụng mã "$raw".';
        });
        return;
      }
    }

    _benefits.saveCouponSelection(matchAny);
    setState(() {
      _tab = 0;
      if (!matchAny.shipping) _selectedProductCouponId = matchAny.id;
      _inputError = false;
      _inputMessage = matchAny.shipping
          ? (isEn
              ? 'Saved Freeship "${matchAny.id}" — stackable with 1 product discount!'
              : 'Đã lưu mã Freeship "${matchAny.id}" — dùng kèm được thêm 1 mã giảm giá sản phẩm!')
          : (isEn
              ? 'Saved "${matchAny.id}" — stackable with 1 Freeship voucher!'
              : 'Đã lưu mã "${matchAny.id}" — dùng kèm được thêm 1 mã Freeship!');
    });
    _codeInput.clear();
  }

  String _offerHeadline(ShopCoupon coupon, String language) {
    final isEn = language == 'en';
    if (coupon.shipping) {
      return isEn ? 'Free nationwide shipping' : 'Miễn phí vận chuyển';
    }
    final maxText = coupon.maxUsd > 0
        ? (isEn
            ? 'up to ${formatShopMoney(coupon.maxUsd, language: language)}'
            : 'tối đa ${formatShopMoney(coupon.maxUsd, language: language)}')
        : '';
    return isEn
        ? '${coupon.percent}% off${maxText.isNotEmpty ? ' · $maxText' : ''}'
        : 'Giảm ${coupon.percent}%${maxText.isNotEmpty ? ' · $maxText' : ''}';
  }

  bool _isCouponCurrentlyActive(ShopCoupon coupon, bool isPickerMode) {
    final code = coupon.id.toUpperCase();
    final selected = coupon.shipping
        ? _benefits.selectedShippingCoupon.value
        : _benefits.selectedProductCoupon.value;
    if (selected != null) return selected.id.toUpperCase() == code;
    if (coupon.shipping ? _shippingCouponCleared : _productCouponCleared) return false;
    if (isPickerMode) {
      if (coupon.shipping) {
        final s = widget.currentlyAppliedShippingCode?.toUpperCase() ?? '';
        final legacy = widget.currentlyAppliedCode?.toUpperCase() ?? '';
        return s == code || legacy == code;
      } else {
        final p = widget.currentlyAppliedProductCode?.toUpperCase() ?? '';
        final legacy = widget.currentlyAppliedCode?.toUpperCase() ?? '';
        return p == code || legacy == code;
      }
    }
    return coupon.shipping
        ? _benefits.selectedShippingCoupon.value?.id.toUpperCase() == code
        : _benefits.selectedProductCoupon.value?.id.toUpperCase() == code;
  }

  Widget _buildSectionHeader({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required int count,
  }) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final inkCol = dark ? const Color(0xFFE6EFE9) : _ink;
    final mutedCol = dark ? const Color(0xFF9EB0A6) : _muted;
    final subtleBg = dark ? const Color(0xFF1B2B24) : _brandSoft;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 6),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: subtleBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 15,
              color: dark ? const Color(0xFFD5E5D8) : _brand,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              '$title ($count)',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
                color: inkCol,
              ),
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11.5,
              color: mutedCol,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = dark ? const Color(0xFF14201B) : Colors.white;
    final subtleBg = dark ? const Color(0xFF1B2B24) : const Color(0xFFF5F8F6);
    final borderCol = dark ? const Color(0xFF24362D) : _border;
    final inkCol = dark ? const Color(0xFFE6EFE9) : _ink;
    final mutedCol = dark ? const Color(0xFF9EB0A6) : _muted;
    final language = Localizations.localeOf(context).languageCode;
    final isEn = language == 'en';
    final isPickerMode = widget.subtotal != null;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: TAppbar(
        showBackArrow: true,
        leadingOnPressed: () => Navigator.of(context).pop<ShopCoupon?>(null),
        title: Text(
          isPickerMode
              ? (isEn ? 'Select Voucher' : 'Chọn mã ưu đãi')
              : (isEn ? 'My Vouchers' : 'Mã ưu đãi'),
          style: shopAppbarTitleStyle,
        ),
      ),
      body: ShopScrollUnderHeader(
        header: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF0E2A21),
                      Color(0xFF173E32),
                      Color(0xFF1E4E3F),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x180B221A),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 42,
                            child: TextField(
                              controller: _codeInput,
                              textCapitalization: TextCapitalization.characters,
                              onSubmitted: (_) => _applyTypedCode(language),
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF15201B),
                                letterSpacing: 0.6,
                              ),
                              decoration: InputDecoration(
                                hintText: isEn
                                    ? 'Enter Freeship or Discount code'
                                    : 'Nhập mã Freeship hoặc Giảm giá...',
                                hintStyle: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w400,
                                  letterSpacing: 0,
                                  color: Color(0xFF64756C),
                                ),
                                prefixIcon: const Icon(
                                  Iconsax.ticket_discount,
                                  size: 18,
                                  color: Color(0xFF173E32),
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(11),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(11),
                                  borderSide: BorderSide.none,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(11),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFDDEABB),
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 42,
                          child: FilledButton(
                            onPressed: () => _applyTypedCode(language),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFDDEABB),
                              foregroundColor: const Color(0xFF102B23),
                              elevation: 0,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                            child: Text(
                              isEn ? 'Apply' : 'Áp mã',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_inputMessage != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _inputMessage!,
                        softWrap: true,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _inputError
                              ? const Color(0xFFFECACA)
                              : const Color(0xFFDDEABB),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      isEn
                          ? 'Combine up to 1 Free Shipping + 1 Product Discount per order.'
                          : 'Áp dụng đồng thời tối đa 1 Mã Freeship + 1 Mã giảm giá sản phẩm.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.white.withValues(alpha: 0.80),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Obx(() {
                final all = _benefits.coupons;
                final counts = [
                  all
                      .where((c) =>
                          !_benefits.used.contains(c.id) &&
                          _benefits.now().isBefore(c.expires))
                      .length,
                  all.where((c) => _benefits.used.contains(c.id)).length,
                  all
                      .where((c) =>
                          !_benefits.used.contains(c.id) &&
                          !_benefits.now().isBefore(c.expires))
                      .length,
                ];
                final labels = isEn
                    ? ['Available', 'Used', 'Expired']
                    : ['Dùng được', 'Đã dùng', 'Hết hạn'];
                return ShopFilterTabs(
                  tabs: [
                    for (var index = 0; index < labels.length; index++)
                      ShopFilterTab(
                        label: labels[index],
                        count: counts[index],
                        selected: _tab == index,
                        onTap: () => setState(() => _tab = index),
                      ),
                  ],
                );
              }),
            ],
          ),
        ),
        body: ShopTabBody(
          index: _tab,
          child: Obx(() {
            _benefits.revision.value;
            _benefits.selectedProductCoupon.value;
            _benefits.selectedShippingCoupon.value;

            final effSub = _effectiveSubtotal;

            Widget emptyVouchers() => Container(
                  margin: const EdgeInsets.only(top: 24),
                  padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 20),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: borderCol),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: subtleBg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Iconsax.ticket_discount,
                          size: 22,
                          color: dark ? const Color(0xFFD5E5D8) : _brand,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ShopText(
                        'No coupons in this section.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: mutedCol, fontSize: 13.5),
                      ),
                    ],
                  ),
                );

            if (_tab != 0) {
              final otherCoupons = _tab == 1
                  ? _benefits.coupons
                      .where((c) => _benefits.used.contains(c.id))
                      .toList()
                  : _benefits.coupons
                      .where((c) =>
                          !_benefits.used.contains(c.id) &&
                          !_benefits.now().isBefore(c.expires))
                      .toList();

              return RefreshIndicator(
                onRefresh: _benefits.initialize,
                color: _brand,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                  children: [
                    if (otherCoupons.isEmpty) emptyVouchers(),
                    for (final coupon in otherCoupons)
                      _buildHarmoniousVoucherCard(
                        context: context,
                        coupon: coupon,
                        language: language,
                        isEn: isEn,
                        isPickerMode: isPickerMode,
                        effectiveSubtotal: effSub,
                        isBestRecommended: false,
                        isSelectedCard: false,
                        isCurrentlyApplied: false,
                      ),
                  ],
                ),
              );
            }

            final shippingCoupons = _benefits.sortedShippingCouponsFor(effSub);
            final productCoupons = _benefits.sortedProductCouponsFor(effSub);
            final bestShip = _benefits.bestShippingCouponFor(effSub);
            final bestProd = _benefits.bestProductCouponFor(effSub);

            final activeProdCoupon = productCoupons.firstWhereOrNull(
                  (c) =>
                      c.id.toUpperCase() ==
                      (_selectedProductCouponId ?? '').toUpperCase(),
                ) ??
                bestProd ??
                productCoupons.firstOrNull;

            Widget buildShippingSection() {
              if (shippingCoupons.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(
                    context: context,
                    icon: Icons.local_shipping_outlined,
                    title: isEn
                        ? 'Free Shipping Vouchers'
                        : 'Mã Miễn phí vận chuyển',
                    subtitle: isEn ? 'Max 1' : 'Tối đa 1 mã',
                    count: shippingCoupons.length,
                  ),
                  for (final coupon in shippingCoupons)
                    _buildHarmoniousVoucherCard(
                      context: context,
                      coupon: coupon,
                      language: language,
                      isEn: isEn,
                      isPickerMode: isPickerMode,
                      effectiveSubtotal: effSub,
                      isBestRecommended: bestShip?.id == coupon.id,
                      isSelectedCard: false,
                      isCurrentlyApplied:
                          _isCouponCurrentlyActive(coupon, isPickerMode),
                    ),
                  const SizedBox(height: 12),
                ],
              );
            }

            Widget buildProductSection() {
              if (productCoupons.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(
                    context: context,
                    icon: Iconsax.ticket_discount,
                    title: isEn
                        ? 'Product Discount Vouchers'
                        : 'Mã Giảm giá sản phẩm',
                    subtitle: isEn ? 'Max 1' : 'Tối đa 1 mã',
                    count: productCoupons.length,
                  ),
                  for (final coupon in productCoupons)
                    _buildHarmoniousVoucherCard(
                      context: context,
                      coupon: coupon,
                      language: language,
                      isEn: isEn,
                      isPickerMode: isPickerMode,
                      effectiveSubtotal: effSub,
                      isBestRecommended: bestProd?.id == coupon.id,
                      isSelectedCard:
                          !isPickerMode && activeProdCoupon?.id == coupon.id,
                      isCurrentlyApplied:
                          _isCouponCurrentlyActive(coupon, isPickerMode),
                    ),
                  const SizedBox(height: 12),
                ],
              );
            }

            return RefreshIndicator(
              onRefresh: _benefits.initialize,
              color: _brand,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                children: [
                  if (shippingCoupons.isEmpty && productCoupons.isEmpty)
                    emptyVouchers(),

                  if (widget.focusShippingFirst) ...[
                    buildShippingSection(),
                    buildProductSection(),
                  ] else ...[
                    buildProductSection(),
                    buildShippingSection(),
                  ],

                  if (!isPickerMode && _productsFuture != null)
                    FutureBuilder<List<ProductModel>>(
                      future: _productsFuture,
                      builder: (context, snap) {
                        final allShoes = snap.data ?? const <ProductModel>[];
                        if (allShoes.isEmpty) return const SizedBox.shrink();
                        final minUsd = activeProdCoupon?.minUsd ?? 0;
                        final eligibleShoes = allShoes.where((p) {
                          final base =
                              (p.salePrice > 0 && p.salePrice < p.price)
                                  ? p.salePrice
                                  : p.price;
                          return base >= minUsd;
                        }).toList();
                        final displayShoes = (eligibleShoes.isNotEmpty
                                ? eligibleShoes
                                : allShoes)
                            .take(12)
                            .toList();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 6, bottom: 12),
                              child: Divider(height: 1, color: borderCol),
                            ),
                            Text(
                              activeProdCoupon != null
                                  ? (isEn
                                      ? 'Sneakers eligible for ${activeProdCoupon.id}'
                                      : 'Sản phẩm áp dụng mã ${activeProdCoupon.id}')
                                  : (isEn
                                      ? 'Featured sneakers'
                                      : 'Sản phẩm ưu đãi'),
                              softWrap: true,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                                color: inkCol,
                              ),
                            ),
                            const SizedBox(height: 12),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: displayShoes.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                mainAxisExtent: 224,
                              ),
                              itemBuilder: (context, idx) {
                                final shoe = displayShoes[idx];
                                final basePrice = (shoe.salePrice > 0 &&
                                        shoe.salePrice < shoe.price)
                                    ? shoe.salePrice
                                    : shoe.price;
                                final afterVoucher =
                                    _priceAfterCoupon(shoe, activeProdCoupon);
                                final hasExtraOff = afterVoucher < basePrice;

                                return Material(
                                  color: cardBg,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    side: BorderSide(color: borderCol),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(14),
                                    onTap: () {
                                      if (activeProdCoupon != null) {
                                        _benefits.selectedProductCoupon.value =
                                            activeProdCoupon;
                                      }
                                      Get.to(() => ProductDetail(product: shoe));
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(11),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Container(
                                              width: double.infinity,
                                              padding: const EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                color: subtleBg,
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Center(
                                                child: CachedNetworkImage(
                                                  imageUrl: shoe.thumbnail,
                                                  fit: BoxFit.contain,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 9),
                                          Text(
                                            shoe.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13,
                                              color: inkCol,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            formatShopMoney(
                                              afterVoucher,
                                              language: language,
                                            ),
                                            style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13.5,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures()
                                              ],
                                              color: dark
                                                  ? const Color(0xFFDDEABB)
                                                  : _brand,
                                            ),
                                          ),
                                          if (hasExtraOff || shoe.salePrice > 0)
                                            Text(
                                              formatShopMoney(
                                                shoe.price,
                                                language: language,
                                              ),
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontFeatures: const [
                                                  FontFeature.tabularFigures()
                                                ],
                                                color: mutedCol,
                                                decoration:
                                                    TextDecoration.lineThrough,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        );
                      },
                    ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildHarmoniousVoucherCard({
    required BuildContext context,
    required ShopCoupon coupon,
    required String language,
    required bool isEn,
    required bool isPickerMode,
    required double? effectiveSubtotal,
    required bool isBestRecommended,
    required bool isSelectedCard,
    required bool isCurrentlyApplied,
  }) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = dark ? const Color(0xFF14201B) : Colors.white;
    final borderCol = dark ? const Color(0xFF24362D) : _border;
    final inkCol = dark ? const Color(0xFFE6EFE9) : _ink;
    final mutedCol = dark ? const Color(0xFF9EB0A6) : _muted;
    final accentCol = dark ? const Color(0xFFD5E5D8) : _brand;

    final isAvailableTab = _tab == 0;
    final hasSubtotal = effectiveSubtotal != null && effectiveSubtotal > 0;
    final canUse = isAvailableTab &&
        (!hasSubtotal || _benefits.eligible(coupon, effectiveSubtotal));
    final savings =
        (hasSubtotal && canUse) ? coupon.discount(effectiveSubtotal) : 0.0;
    final missingAmount = (hasSubtotal && !canUse)
        ? (coupon.minUsd - effectiveSubtotal).clamp(0.0, double.infinity)
        : 0.0;

    final expText = DateFormat('dd/MM/yyyy').format(
      coupon.expires.subtract(const Duration(days: 1)),
    );
    final minOrderText = coupon.minUsd > 0
        ? (isEn
            ? 'Min ${formatShopMoney(coupon.minUsd, language: language)}'
            : 'Đơn từ ${formatShopMoney(coupon.minUsd, language: language)}')
        : (isEn ? 'No min spend' : 'Đơn 0đ');

    final isHighlighted = canUse && (isCurrentlyApplied || isSelectedCard);
    final stubDark = canUse && isAvailableTab;
    final stubBg = stubDark
        ? (coupon.shipping
            ? const Color(0xFF1C4B3C)
            : const Color(0xFF13362B))
        : (dark ? const Color(0xFF18221D) : const Color(0xFFEEF2EF));
    final stubPrimaryText = stubDark ? const Color(0xFFDDEABB) : mutedCol;
    final stubSecondaryText = stubDark
        ? Colors.white.withValues(alpha: 0.85)
        : mutedCol;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isHighlighted ? accentCol : borderCol,
            width: isHighlighted ? 1.5 : 1.0,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            if (!coupon.shipping) {
              setState(() => _selectedProductCouponId = coupon.id);
            }
          },
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Tactile VELORA Deep Forest retail ticket stub
                Container(
                  width: 90,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 12,
                  ),
                  color: stubBg,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: stubDark
                              ? Colors.white.withValues(alpha: 0.12)
                              : Colors.black.withValues(alpha: 0.05),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          coupon.shipping
                              ? Iconsax.truck_fast
                              : Iconsax.discount_shape,
                          size: 13,
                          color: stubPrimaryText,
                        ),
                      ),
                      const SizedBox(height: 5),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          coupon.shipping ? 'FREESHIP' : '-${coupon.percent}%',
                          style: TextStyle(
                            color: stubPrimaryText,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        coupon.shipping
                            ? (isEn ? 'Shipping' : 'Freeship')
                            : (isEn ? 'Product' : 'Sản phẩm'),
                        style: TextStyle(
                          color: stubSecondaryText,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                // Perforated ticket seam with top/bottom notches
                SizedBox(
                  width: 12,
                  child: CustomPaint(
                    painter: _TicketPerforationPainter(
                      notchFill: dark
                          ? const Color(0xFF0E1813)
                          : const Color(0xFFF6F8F6),
                      borderColor: isHighlighted ? accentCol : borderCol,
                      dashColor: borderCol,
                    ),
                  ),
                ),

                // 2. Center details + single restrained status badge
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(6, 11, 8, 11),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (isAvailableTab)
                              _buildSingleSoftBadge(
                                dark: dark,
                                isBestRecommended: isBestRecommended,
                                canUse: canUse,
                                hasSubtotal: hasSubtotal,
                                isEn: isEn,
                              ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: dark
                                    ? const Color(0xFF1B2B24)
                                    : const Color(0xFFF3F6F4),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                coupon.id,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: canUse ? inkCol : mutedCol,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _offerHeadline(coupon, language),
                          softWrap: true,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: canUse ? inkCol : mutedCol,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '$minOrderText · HSD $expText',
                          softWrap: true,
                          style: TextStyle(
                            fontSize: 11,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: mutedCol,
                          ),
                        ),
                        if (isAvailableTab && hasSubtotal) ...[
                          const SizedBox(height: 3),
                          if (canUse && savings > 0)
                            Text(
                              isEn
                                  ? 'Saves ${formatShopMoney(savings, language: language)}'
                                  : 'Giảm ${formatShopMoney(savings, language: language)}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ],
                                color: accentCol,
                              ),
                            )
                          else if (!canUse && missingAmount > 0)
                            Text(
                              isEn
                                  ? 'Add ${formatShopMoney(missingAmount, language: language)} more'
                                  : 'Mua thêm ${formatShopMoney(missingAmount, language: language)}',
                              softWrap: true,
                              style: TextStyle(
                                fontSize: 11,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ],
                                color: mutedCol,
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),

                // 3. Action button
                if (isAvailableTab)
                  Padding(
                    padding: const EdgeInsets.only(right: 11),
                    child: Center(
                      child: isPickerMode
                          ? OutlinedButton(
                              onPressed: canUse
                                  ? () {
                                      if (isCurrentlyApplied) {
                                        setState(() {
                                          if (coupon.shipping) {
                                            _benefits
                                                .selectedShippingCoupon.value = null;
                                            _shippingCouponCleared = true;
                                          } else {
                                            _benefits
                                                .selectedProductCoupon.value = null;
                                            _selectedProductCouponId = null;
                                            _productCouponCleared = true;
                                          }
                                        });
                                      } else {
                                        _benefits.saveCouponSelection(coupon);
                                      }
                                    }
                                  : null,
                              style: OutlinedButton.styleFrom(
                                backgroundColor: canUse &&
                                        (isBestRecommended ||
                                            isCurrentlyApplied)
                                    ? _brand
                                    : cardBg,
                                foregroundColor: canUse
                                    ? ((isBestRecommended || isCurrentlyApplied)
                                        ? Colors.white
                                        : accentCol)
                                    : mutedCol,
                                side: BorderSide(
                                  color: canUse ? accentCol : borderCol,
                                ),
                                minimumSize: const Size(76, 34),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 6,
                                ),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(9),
                                ),
                              ),
                              child: isCurrentlyApplied
                                  ? Text(
                                      isEn ? 'Remove' : 'Bỏ áp dụng',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    )
                                  : ShopText(
                                      canUse ? 'Apply' : 'Chưa đủ',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: canUse
                                            ? (isBestRecommended
                                                ? Colors.white
                                                : accentCol)
                                            : mutedCol,
                                      ),
                                    ),
                            )
                          : OutlinedButton(
                              onPressed: () {
                                if (!coupon.shipping) {
                                  setState(() =>
                                      _selectedProductCouponId = coupon.id);
                                }
                                if (isCurrentlyApplied) {
                                  if (Get.isRegistered<CartController>() &&
                                      CartController
                                          .instance.cartItems.isNotEmpty) {
                                    Get.to(() => const CartScreen());
                                  } else {
                                    if (coupon.shipping) {
                                      _benefits.selectedShippingCoupon.value =
                                          null;
                                    } else {
                                      _benefits.selectedProductCoupon.value =
                                          null;
                                    }
                                  }
                                  return;
                                }
                                _benefits.saveCouponSelection(coupon);
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      behavior: SnackBarBehavior.floating,
                                      duration: const Duration(seconds: 2),
                                      content: Text(
                                        isEn
                                            ? 'Saved ${coupon.id} — auto-applied at checkout.'
                                            : 'Đã lưu mã ${coupon.id} — tự động áp khi Thanh toán.',
                                      ),
                                    ),
                                  );
                              },
                              style: OutlinedButton.styleFrom(
                                backgroundColor: isCurrentlyApplied
                                    ? (dark ? const Color(0xFF1B2E25) : _brandSoft)
                                    : _brand,
                                foregroundColor: isCurrentlyApplied
                                    ? accentCol
                                    : Colors.white,
                                side: BorderSide(color: accentCol),
                                minimumSize: const Size(76, 34),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 6,
                                ),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(9),
                                ),
                              ),
                              child: Text(
                                isCurrentlyApplied
                                    ? (isEn ? 'Saved' : 'Đã lưu')
                                    : (isEn ? 'Save' : 'Dùng mã'),
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Center(
                      child: Text(
                        _tab == 1
                            ? (isEn ? 'Used' : 'Đã dùng')
                            : (isEn ? 'Expired' : 'Hết hạn'),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: mutedCol,
                        ),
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

  Widget _buildSingleSoftBadge({
    required bool dark,
    required bool isBestRecommended,
    required bool canUse,
    required bool hasSubtotal,
    required bool isEn,
  }) {
    if (isBestRecommended && canUse) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 2),
        decoration: BoxDecoration(
          color: _brand,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          hasSubtotal
              ? (isEn ? 'Best choice' : 'Đề xuất tốt nhất')
              : (isEn ? 'Recommended' : 'Đề xuất dùng'),
          style: const TextStyle(
            color: Color(0xFFDDEABB),
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    if (canUse) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 2),
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF1B2E25) : _brandSoft,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          isEn ? 'Eligible' : 'Đề xuất dùng',
          style: TextStyle(
            color: dark ? const Color(0xFFD5E5D8) : _brand,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 2),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF1D2823) : const Color(0xFFF1F4F2),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        isEn ? 'Min not met' : 'Chưa đủ điều kiện',
        style: TextStyle(
          color: dark ? const Color(0xFF9EB0A6) : _muted,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _TicketPerforationPainter extends CustomPainter {
  const _TicketPerforationPainter({
    required this.notchFill,
    required this.borderColor,
    required this.dashColor,
  });

  final Color notchFill;
  final Color borderColor;
  final Color dashColor;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    const notchRadius = 5.0;

    final dashPaint = Paint()
      ..color = dashColor
      ..strokeWidth = 1.1;
    for (double y = notchRadius + 4; y < size.height - notchRadius - 4; y += 6) {
      canvas.drawLine(
        Offset(cx, y),
        Offset(cx, (y + 3).clamp(0, size.height - notchRadius - 4)),
        dashPaint,
      );
    }

    final fillPaint = Paint()..color = notchFill;
    final strokePaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(Offset(cx, 0), notchRadius, fillPaint);
    canvas.drawCircle(Offset(cx, 0), notchRadius, strokePaint);
    canvas.drawCircle(Offset(cx, size.height), notchRadius, fillPaint);
    canvas.drawCircle(Offset(cx, size.height), notchRadius, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _TicketPerforationPainter oldDelegate) =>
      notchFill != oldDelegate.notchFill ||
      borderColor != oldDelegate.borderColor ||
      dashColor != oldDelegate.dashColor;
}
