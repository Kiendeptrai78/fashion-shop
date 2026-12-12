import 'package:fashion_business_app/common/widgets/appbar/appbar.dart';
import 'package:fashion_business_app/utils/localization/shop_locale.dart';
import 'package:flutter/material.dart';

/// Shared, scrollable account flow with room for the keyboard and large text.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.title, required this.subtitle,
    required this.child, this.showBack = true, this.onBack, this.hero,
    this.symbol, this.actions});
  final String title, subtitle;
  final Widget child;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? hero;
  final IconData? symbol;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final isWide = MediaQuery.sizeOf(context).width >= 600;
    final ink = dark ? const Color(0xFFE4ECE7) : const Color(0xFF173E32);
    final cardBg = dark ? const Color(0xFF14211B) : Colors.white;
    final cardBorder =
        dark ? const Color(0xFF253A30) : const Color(0xFFE1E9E3);

    final formColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hero != null) ...[hero!, const SizedBox(height: 24)],
        if (symbol != null) ...[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: dark ? const Color(0xFF1C3027) : const Color(0xFF173E32),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(symbol, size: 22, color: const Color(0xFFDDEABB)),
          ),
          const SizedBox(height: 20),
        ],
        ShopText(
          title,
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w700,
            height: 1.22,
            letterSpacing: -0.5,
            color: ink,
          ),
        ),
        const SizedBox(height: 8),
        ShopText(
          subtitle,
          style: TextStyle(
            fontSize: 13.5,
            height: 1.6,
            color: dark ? const Color(0xFFA7B8AE) : const Color(0xFF56685E),
          ),
        ),
        const SizedBox(height: 24),
        AutofillGroup(child: child),
      ],
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: isWide
          ? (dark ? const Color(0xFF0C1612) : const Color(0xFFF2F5F3))
          : null,
      appBar: TAppbar(
        showBackArrow: showBack,
        leadingOnPressed: onBack,
        title: Text(
          'VELORA',
          style: shopAppbarTitleStyle.copyWith(letterSpacing: 3),
        ),
        actions: actions,
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: shopAppbarContentPadding(
          context,
          EdgeInsets.fromLTRB(24, isWide ? 36 : 20, 24, 28),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: isWide
                ? Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: cardBorder),
                      boxShadow: dark
                          ? null
                          : const [
                              BoxShadow(
                                color: Color(0x0D0F172A),
                                blurRadius: 24,
                                offset: Offset(0, 8),
                              ),
                            ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(height: 4, color: const Color(0xFF173E32)),
                        Padding(
                          padding: const EdgeInsets.all(28),
                          child: formColumn,
                        ),
                      ],
                    ),
                  )
                : formColumn,
          ),
        ),
      ),
    );
  }
}
