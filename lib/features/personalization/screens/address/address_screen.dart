import 'package:fashion_business_app/common/widgets/dialogs/velora_confirm_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:fashion_business_app/common/widgets/appbar/appbar.dart';
import 'package:fashion_business_app/features/personalization/controllers/address_controller.dart';
import 'package:fashion_business_app/features/personalization/models/address_model.dart';
import 'package:fashion_business_app/features/personalization/screens/address/add_new_address.dart';
import 'package:fashion_business_app/features/personalization/screens/address/widgets/single_address.dart';
import 'package:fashion_business_app/utils/localization/shop_locale.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});
  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  final _controller = AddressController.instance;
  late Future<List<AddressModel>> _addresses;
  late Worker _changes;

  @override
  void initState() {
    super.initState();
    _addresses = _controller.getAllUserAddresses();
    _changes = ever(_controller.refreshData, (_) => _reload());
  }

  Future<void> _reload() async {
    final request = _controller.getAllUserAddresses();
    setState(() { _addresses = request; });
    try { await request; } catch (_) { /* Rendered by FutureBuilder. */ }
  }

  Future<void> _confirmDelete(AddressModel address) async {
    final confirmed = await showVeloraConfirmDialog(
      context,
      title: 'Xóa địa chỉ này?',
      message: 'Địa chỉ của ${address.name} (${address.city}) sẽ bị xóa khỏi sổ địa chỉ nhận hàng của bạn.',
      confirmLabel: 'Xóa địa chỉ',
      cancelLabel: 'Hủy',
      destructive: true,
    );
    if (confirmed == true) {
      await _controller.deleteAddress(address);
    }
  }

  @override
  void dispose() { _changes.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final cardColor = dark ? const Color(0xFF14201B) : Colors.white;
    final subtleBg = dark ? const Color(0xFF1B2B24) : const Color(0xFFF3F6F4);
    final borderColor = dark ? const Color(0xFF24362D) : const Color(0xFFE5EAE6);
    final accent = dark ? const Color(0xFFD5E5D8) : const Color(0xFF173E32);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const TAppbar(
        showBackArrow: true,
        title: ShopText('My Address', style: shopAppbarTitleStyle),
      ),
      body: FutureBuilder<List<AddressModel>>(
        future: _addresses,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(strokeWidth: 2));
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const ShopText('Couldn’t load addresses.'),
                  TextButton(onPressed: _reload, child: const ShopText('Try again')),
                ],
              ),
            );
          }
          final addresses = snapshot.data ?? [];
          return RefreshIndicator(
            onRefresh: _reload,
            color: const Color(0xFF173E32),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: shopAppbarContentPadding(
                context,
                const EdgeInsets.fromLTRB(18, 12, 18, 24),
              ),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (addresses.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(left: 2, bottom: 12),
                            child: ShopText(
                              'Choose where your next pair arrives.',
                              style: TextStyle(
                                fontSize: 13,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        if (addresses.isEmpty)
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(top: 32),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 44),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: borderColor),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: subtleBg,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(Iconsax.location, size: 24, color: accent),
                                ),
                                const SizedBox(height: 16),
                                ShopText(
                                  'My Address',
                                  style: TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                ShopText(
                                  'Add your first address to make checkout easier.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    height: 1.5,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        for (final address in addresses)
                          TSingleAddress(
                            address: address,
                            onTap: () => _controller.selectAddress(address),
                            onEdit: () => Get.to(() => AddNewAddressScreen(editingAddress: address)),
                            onDelete: () => _confirmDelete(address),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(18, 10, 18, 18),
        child: ElevatedButton(
          onPressed: () => Get.to(() => const AddNewAddressScreen()),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add, size: 18),
              SizedBox(width: 8),
              ShopText('Add new address'),
            ],
          ),
        ),
      ),
    );
  }
}
