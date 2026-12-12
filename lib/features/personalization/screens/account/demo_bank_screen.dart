import 'package:fashion_business_app/common/widgets/glass/shop_overlays.dart';
import 'package:fashion_business_app/common/widgets/glass/shop_glass.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:iconsax/iconsax.dart';
import 'package:fashion_business_app/common/widgets/appbar/appbar.dart';
import 'package:fashion_business_app/features/personalization/services/customer_benefits.dart';
import 'package:fashion_business_app/utils/localization/shop_locale.dart';

class DemoBankScreen extends StatefulWidget {
  const DemoBankScreen({super.key});

  @override
  State<DemoBankScreen> createState() => _DemoBankScreenState();
}

class _DemoBankScreenState extends State<DemoBankScreen> {
  bool _showBalance = false;

  Future<void> _topUp(BuildContext context) async {
    var amount = 10000000;
    final language = Localizations.localeOf(context).languageCode;
    final confirmed = await showShopBottomSheet<bool>(context: context, isScrollControlled: true,
      builder: (sheet) => SafeArea(child: StatefulBuilder(builder: (context, update) => Padding(
        padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            const ShopText('Top up balance', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),
            Wrap(spacing: 8, runSpacing: 8, children: [for (final value in [5000000, 10000000, 20000000])
              ChoiceChip(selected: amount == value, onSelected: (_) => update(() => amount = value),
                selectedColor: Theme.of(context).colorScheme.primary,
                label: Text(formatShopMoney(value / usdToVnd, language: language), style: TextStyle(
                    color: amount == value ? Colors.white : Theme.of(context).colorScheme.primary))),
            ]),
            const SizedBox(height: 20),
            const ShopText('Test funds only. No money is taken from a bank account.',
                style: TextStyle(fontSize: 12, height: 1.6)),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => Navigator.pop(sheet, true),
                child: const ShopText('Confirm top-up'))),
          ],
        ),
      ))));
    if (confirmed != true) return;
    try { await CustomerBenefits.instance.topUp(amountVnd: amount); } catch (_) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: ShopText('Couldn’t save. Please try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final benefits = CustomerBenefits.instance;
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final isEn = language == 'en';
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: TAppbar(showBackArrow: true, title: const ShopText('Payment account',
          style: shopAppbarTitleStyle), actions: [
        ShopGlassIconButton(
          tooltip: 'Account information'.tr,
          icon: Icons.info_outline,
          onPressed: () => showDialog(
            context: context,
            builder: (dialog) {
              final dark = Theme.of(dialog).brightness == Brightness.dark;
              return ShopGlassDialog(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: ShopGlassDecoration(
                          color: dark ? const Color(0xFF1E372D) : const Color(0xFFEAF2EE),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Iconsax.info_circle,
                          color: dark ? const Color(0xFFDDEABB) : const Color(0xFF173E32),
                          size: 25,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const ShopText(
                        'Account information',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      ShopText(
                        'Test funds only. No money is taken from a bank account.',
                        textAlign: TextAlign.center,
                        style: Theme.of(dialog).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(dialog).hintColor,
                              height: 1.5,
                            ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => Navigator.pop(dialog),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF173E32),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const ShopText('Close', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ]),
      body: Obx(() {
        final dark = theme.brightness == Brightness.dark;
        final cardColor = dark ? const Color(0xFF14201B) : Colors.white;
        final subtleBg = dark ? const Color(0xFF1B2B24) : const Color(0xFFF3F6F4);
        final borderColor = dark ? const Color(0xFF24362D) : const Color(0xFFE5EAE6);
        final accent = dark ? const Color(0xFFD5E5D8) : const Color(0xFF173E32);

        return ListView(
          padding: shopAppbarContentPadding(
            context,
            const EdgeInsets.fromLTRB(20, 14, 20, 32),
          ),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFF132F25),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFDDEABB).withValues(alpha: 0.16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: ShopText(
                          'SHOPPING WALLET',
                          style: TextStyle(
                            color: Color(0xFFDDEABB),
                            letterSpacing: 1.6,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('toggle-wallet-balance-visibility'),
                        visualDensity: VisualDensity.compact,
                        tooltip: _showBalance
                            ? (isEn ? 'Hide balance' : 'Ẩn số dư')
                            : (isEn ? 'Show balance' : 'Hiện số dư'),
                        onPressed: () => setState(() => _showBalance = !_showBalance),
                        icon: Icon(
                          _showBalance ? Iconsax.eye : Iconsax.eye_slash,
                          color: const Color(0xFFDDEABB),
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const ShopText(
                    'Available balance',
                    style: TextStyle(color: Colors.white70, fontSize: 12.5),
                  ),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: () => setState(() => _showBalance = !_showBalance),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _showBalance
                                ? formatShopMoney(
                                    benefits.balanceVnd / usdToVnd,
                                    language: language,
                                  )
                                : (isEn ? '••••••••' : '•••••••• ₫'),
                            style: const TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.w700,
                              fontFeatures: [FontFeature.tabularFigures()],
                              color: Colors.white,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _showBalance
                        ? (isEn
                            ? 'Tap eye icon to hide balance'
                            : 'Chạm biểu tượng mắt để ẩn số dư')
                        : (isEn
                            ? 'Tap balance or eye icon to reveal'
                            : 'Chạm để hiện số dư tài khoản'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 11.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_outline, size: 15, color: Color(0xFFDDEABB)),
                        SizedBox(width: 7),
                        Flexible(
                          child: ShopText(
                            'Ready for checkout',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: benefits.busy.value ? null : () => _topUp(context),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add, size: 19),
                  SizedBox(width: 8),
                  ShopText('Top up balance'),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const ShopText(
              'Transaction history',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: -0.3),
            ),
            const SizedBox(height: 12),
            if (benefits.ledger.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: subtleBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Iconsax.receipt_item, size: 21, color: accent),
                    ),
                    const SizedBox(height: 12),
                    ShopText(
                      'No transactions yet.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 13),
                    ),
                  ],
                ),
              )
            else
              Material(
                color: cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: borderColor),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (var i = 0; i < benefits.ledger.length; i++) ...[
                      if (i > 0)
                        Divider(height: 1, indent: 60, endIndent: 14, color: borderColor),
                      Builder(builder: (_) {
                        final entry = benefits.ledger[i];
                        final positive = (entry['amount'] as num) > 0;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: subtleBg,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  positive ? Icons.south_west_rounded : Icons.north_east_rounded,
                                  color: accent,
                                  size: 17,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ShopText(
                                      entry['title'] == 'Demo top-up'
                                          ? 'Balance top-up'
                                          : entry['title'] == 'Demo refund'
                                              ? 'Refund'
                                              : 'Order payment',
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      DateFormat.yMMMd(language)
                                          .add_Hm()
                                          .format(DateTime.parse(entry['date']).toLocal()),
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _showBalance
                                    ? '${positive ? '+' : '−'}${formatShopMoney((entry['amount'] as num).abs() / usdToVnd, language: language)}'
                                    : '•••••• ₫',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                  color: positive ? accent : theme.colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
          ],
        );
      }),
    );
  }
}
