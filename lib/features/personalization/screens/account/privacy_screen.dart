import 'package:fashion_business_app/common/widgets/dialogs/velora_confirm_dialog.dart';
import 'package:fashion_business_app/features/personalization/services/account_activity.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:fashion_business_app/common/widgets/appbar/appbar.dart';
import 'package:fashion_business_app/features/personalization/models_shopper_preferences.dart';
import 'package:fashion_business_app/features/personalization/screens/preferences/shopper_onboarding.dart';
import 'package:fashion_business_app/features/personalization/screens/profile/profile_screen.dart';
import 'package:fashion_business_app/utils/localization/shop_locale.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  Future<void> _clear(BuildContext context) async {
    final confirmed = await showVeloraConfirmDialog(
      context,
      title: 'Clear local preferences?',
      message: 'This removes your age group and interests from this device. Your account, orders and bag stay available.',
      confirmLabel: 'Clear preferences',
      cancelLabel: 'Cancel',
      destructive: true,
    );
    if (confirmed != true) return;
    try {
      // Keep completion so deleting preferences does not immediately ask for them again.
      await const ShopperPreferences(completed: true).save();
      await AccountActivity.current?.syncFavoriteCategories(const []);
      await AccountActivity.current?.syncPush();
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: ShopText('Local preferences cleared.')));
    } catch (_) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: ShopText('Couldn’t save. Please try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final cardColor = dark ? const Color(0xFF14201B) : Colors.white;
    final subtleBg = dark ? const Color(0xFF1B2B24) : const Color(0xFFF3F6F4);
    final borderColor = dark ? const Color(0xFF24362D) : const Color(0xFFE5EAE6);
    final accent = dark ? const Color(0xFFD5E5D8) : const Color(0xFF173E32);

    Widget sectionCard({
      required String heading,
      required String description,
      required List<Widget> rows,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 6),
            child: ShopText(
              heading,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 12),
            child: ShopText(
              description,
              style: TextStyle(
                fontSize: 13,
                height: 1.55,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Material(
            color: cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: borderColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0)
                    Divider(height: 1, indent: 58, endIndent: 14, color: borderColor),
                  rows[i],
                ],
              ],
            ),
          ),
        ],
      );
    }

    Widget actionRow({
      required IconData icon,
      required String label,
      required VoidCallback onTap,
      bool destructive = false,
    }) {
      final fg = destructive ? theme.colorScheme.error : theme.colorScheme.onSurface;
      final iconFg = destructive ? theme.colorScheme.error : accent;
      final wellBg = destructive
          ? theme.colorScheme.error.withValues(alpha: 0.09)
          : subtleBg;
      return InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 54),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: wellBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: iconFg),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ShopText(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: fg,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const TAppbar(
        showBackArrow: true,
        title: ShopText('Account Privacy', style: shopAppbarTitleStyle),
      ),
      body: ListView(
        padding: shopAppbarContentPadding(
          context,
          const EdgeInsets.fromLTRB(20, 12, 20, 32),
        ),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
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
                      borderRadius: BorderRadius.all(Radius.circular(18)),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x180B221A),
                          blurRadius: 14,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFFDDEABB)
                                  .withValues(alpha: 0.32),
                            ),
                          ),
                          child: const Icon(
                            Iconsax.shield_tick,
                            size: 21,
                            color: Color(0xFFDDEABB),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const ShopText(
                                'Account Privacy',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              ShopText(
                                'Manage the information you share and the preferences saved on this device.',
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.5,
                                  color: Colors.white.withValues(alpha: 0.82),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  sectionCard(
                    heading: 'On this device',
                    description:
                        'Age stays on this device. Followed collections are synced only when you enable push notifications.',
                    rows: [
                      actionRow(
                        icon: Iconsax.setting_4,
                        label: 'Your preferences',
                        onTap: () => Get.to(() => const ShopperOnboarding(editing: true)),
                      ),
                      actionRow(
                        icon: Iconsax.eraser_1,
                        label: 'Clear preferences',
                        destructive: true,
                        onTap: () => _clear(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  sectionCard(
                    heading: 'Account and purchases',
                    description:
                        'Your profile, delivery addresses and orders are saved to your account so you can use them when shopping.',
                    rows: [
                      actionRow(
                        icon: Iconsax.user_edit,
                        label: 'Manage account',
                        onTap: () => Get.to(() => const ProfileScreen()),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
