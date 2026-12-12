import 'dart:typed_data';

import 'package:fashion_business_app/admin/web/theme/admin_theme.dart';

import 'package:fashion_business_app/admin/web/controllers/admin_web_controller.dart';
import 'package:fashion_business_app/admin/web/data/admin_web_models.dart';
import 'package:fashion_business_app/admin/web/data/admin_web_repository.dart';
import 'package:fashion_business_app/admin/web/screens/admin_login_web_screen.dart';
import 'package:fashion_business_app/admin/web/screens/admin_web_shell.dart';
import 'package:fashion_business_app/admin/web/views/banners_view.dart';
import 'package:fashion_business_app/admin/web/views/brands_view.dart';
import 'package:fashion_business_app/admin/web/views/categories_view.dart';
import 'package:fashion_business_app/admin/web/views/dashboard_view.dart';
import 'package:fashion_business_app/admin/web/views/featured_reels_view.dart';
import 'package:fashion_business_app/admin/web/views/finance_view.dart';
import 'package:fashion_business_app/admin/web/views/notifications_view.dart';
import 'package:fashion_business_app/admin/web/views/orders_view.dart';
import 'package:fashion_business_app/admin/web/views/products_view.dart';
import 'package:fashion_business_app/admin/web/views/returns_view.dart';
import 'package:fashion_business_app/admin/web/views/reviews_view.dart';
import 'package:fashion_business_app/admin/web/views/support_chat_view.dart';
import 'package:fashion_business_app/features/shop/models/return_request_model.dart';
import 'package:fashion_business_app/features/shop/models/support_chat_model.dart';
import 'package:fashion_business_app/admin/web/views/users_view.dart';
import 'package:fashion_business_app/admin/web/views/vouchers_view.dart';
import 'package:fashion_business_app/features/authentication/models/user_model.dart';
import 'package:fashion_business_app/features/personalization/models/address_model.dart';
import 'package:fashion_business_app/features/shop/models/banner_model.dart';
import 'package:fashion_business_app/features/shop/models/brand_model.dart';
import 'package:fashion_business_app/features/shop/models/cart_item_model.dart';
import 'package:fashion_business_app/features/shop/models/category_model.dart';
import 'package:fashion_business_app/features/shop/models/order_model.dart';
import 'package:fashion_business_app/features/shop/models/product_model.dart';
import 'package:fashion_business_app/features/shop/models/product_review_model.dart';
import 'package:fashion_business_app/utils/constants/admin_config.dart';
import 'package:fashion_business_app/utils/constants/enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _FakeAdminWebRepository implements AdminWebRepository {
  final _brand = BrandModel(
    id: 'sneaker-brand-nike',
    name: 'Nike',
    image: '',
    isFeatured: true,
    productsCount: 1,
  );
  final _category = CategoryModel(
    id: 'sneaker-category-running',
    name: 'Running',
    image: '',
    isFeatured: true,
  );

  @override
  Future<List<ProductModel>> fetchProducts() async => [
        ProductModel(
          id: 'p1',
          title: 'Air Force 1',
          stock: 5,
          price: 110,
          salePrice: 95,
          thumbnail: '',
          productType: ProductType.variable.toString(),
          isFeatured: true,
          brand: _brand,
          categoryId: _category.id,
          categoryName: _category.name,
        ),
      ];

  @override
  Future<List<BrandModel>> fetchBrands() async => [_brand];

  @override
  Future<List<CategoryModel>> fetchCategories() async => [_category];

  @override
  Future<List<AdminBannerRecord>> fetchBanners() async => [
        AdminBannerRecord(
          docId: 'b1',
          banner: BannerModel(
            imageUrl: '',
            targetScreen: '/all-products',
            active: true,
            title: 'Made to move.',
            subtitle: 'Explore running',
            sortOrder: 0,
            categoryId: _category.id,
          ),
        ),
      ];

  @override
  Future<List<UserModel>> fetchUsers() async => [
        UserModel(
          id: 'admin-1',
          email: AdminConfig.adminEmail,
          firstName: 'Gia Kien',
          lastName: 'Nguyen',
          username: 'ADMIN',
          phoneNumber: '0328262456',
          profilePicture: '',
          role: 'Admin',
        ),
        UserModel(
          id: 'user-1',
          email: 'customer@example.com',
          firstName: 'Lan',
          lastName: 'Nguyen',
          username: 'LANNGUYEN',
          phoneNumber: '0909876543',
          profilePicture: '',
          role: 'Client',
        ),
      ];

  @override
  Future<List<AdminOrderRecord>> fetchAllOrders(List<UserModel> users) async => [
        AdminOrderRecord(
          docId: 'order-doc-1',
          userId: 'user-1',
          customer: users.last,
          order: OrderModel(
            id: 'ORD-1001',
            userId: 'user-1',
            status: OrderStatus.received,
            totalAmount: 110,
            orderDate: DateTime(2026, 11, 15),
            deliveryDate: DateTime(2026, 11, 18),
            paymentMethod: 'COD',
            items: [
              CartItemModel(
                productId: 'p1',
                title: 'Air Force 1',
                price: 110,
                quantity: 1,
              ),
            ],
          ),
        ),
      ];

  @override
  Future<List<AdminReviewRecord>> fetchAllReviews(
          List<ProductModel> products) async =>
      [
        AdminReviewRecord(
          productId: 'p1',
          productTitle: 'Air Force 1',
          productThumbnail: '',
          purchaseOrderId: 'ORD-1001',
          review: ProductReviewEntry(
            id: 'user-1',
            authorName: 'Lan Nguyen',
            rating: 5,
            text: 'Giày đi rất êm và đúng form!',
            createdAt: DateTime(2026, 11, 19),
          ),
        ),
      ];

  @override
  Future<List<AdminNotificationCampaign>> fetchNotificationCampaigns() async => [
        AdminNotificationCampaign(
          id: 'camp-1',
          titleVi: 'Flash Sale cuối tuần',
          bodyVi: 'Giảm 20% toàn bộ bộ sưu tập Nike.',
          titleEn: 'Weekend Flash Sale',
          bodyEn: '20% off all Nike.',
          kind: 'promo',
          targetId: '',
          audienceLabel: 'Tất cả khách hàng (1)',
          recipientCount: 1,
          createdAt: DateTime(2026, 11, 20),
        ),
      ];

  @override
  Future<List<AdminVoucherRecord>> fetchVouchers() async => [
        AdminVoucherRecord(
          code: 'VELORA20',
          title: 'Ưu đãi 20% cuối tuần',
          percent: 20,
          maxUsd: 25,
          minUsd: 50,
          active: true,
          expires: DateTime(2027, 1, 1),
        ),
      ];

  @override
  Future<int> fetchEnabledPushDevicesCount(List<UserModel> users) async => 2;

  @override
  Future<List<AdminUserInterest>> fetchUserInterests() async => [
        AdminUserInterest(
          userId: 'user-1',
          userName: 'Lan Nguyen',
          userEmail: 'customer@example.com',
          lastQuery: 'Tìm giày chạy bộ Nike dưới 3 triệu',
          interestedBrands: const ['Nike'],
          interestedCategories: const ['Running'],
          interestedCategoryIds: const ['sneaker-category-running'],
          queryCount: 3,
          updatedAt: DateTime(2026, 11, 21),
        ),
      ];

  @override
  Future<List<AdminStockReceipt>> fetchStockReceipts() async => [
        AdminStockReceipt(
          id: 'rcpt-1',
          productId: 'p1',
          productTitle: 'Air Force 1',
          addedQuantity: 20,
          previousStock: 5,
          newStock: 25,
          supplier: 'Kho Tổng VELORA',
          note: 'Nhập bổ sung đợt cuối tháng',
          createdAt: DateTime(2026, 11, 21),
        ),
      ];

  @override
  Future<AdminAutomationSettings> fetchAutomationSettings() async =>
      AdminAutomationSettings.defaults();

  @override
  Future<List<ReturnRequestModel>> fetchReturnRequests() async => [
        ReturnRequestModel(
          id: 'RET-1001',
          orderId: 'ORD-1001',
          userId: 'user-1',
          customerName: 'Lan Nguyen',
          customerPhone: '0909876543',
          pickupAddress: 'Cầu Giấy, Hà Nội',
          productId: 'p1',
          productTitle: 'Air Force 1',
          refundAmountUsd: 110,
          requestedSizeOrColor: 'Đổi sang EU 42',
          type: ReturnRequestType.exchangeSize,
          reasonCategory: 'Giao sai kích cỡ (Size EU)',
          description: 'Mình đặt size 42 nhưng nhận size 40',
          createdAt: DateTime(2026, 11, 22),
        ),
      ];

  @override
  Future<List<SupportChatThreadModel>> fetchSupportChatThreads() async => [
        SupportChatThreadModel(
          userId: 'user-1',
          customerName: 'Lan Nguyen',
          customerEmail: 'customer@example.com',
          lastMessage: 'Mình muốn đổi sang size EU 42 về địa chỉ Cầu Giấy nhé',
          lastSender: 'customer',
          unreadByAdmin: 1,
          unreadByCustomer: 0,
          activeReturnId: 'RET-1001',
          activeProductTitle: 'Air Force 1',
          updatedAt: DateTime(2026, 11, 23),
        ),
      ];

  @override
  Future<void> markSupportChatReadByAdmin(String userId) async {}

  @override
  Future<List<AdminVideoCommentRecord>> fetchAllVideoComments(
          List<ProductModel> products) async =>
      [
        AdminVideoCommentRecord(
          id: 'vc-1',
          productId: 'p1',
          productTitle: 'Air Force 1',
          productThumbnail: '',
          categoryId: _category.id,
          categoryName: _category.name,
          userId: 'user-1',
          authorName: 'Lan Nguyen',
          text: 'Đôi này còn size 41 không shop?',
          createdAt: DateTime(2026, 11, 21),
        ),
      ];

  @override
  Future<List<AddressModel>> fetchUserAddresses(String userId) async => [];

  @override
  Future<String> uploadImage(Uint8List bytes, String filename, String folder) async =>
      'https://example.com/$filename';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  tearDown(() => Get.reset());

  test('AdminConfig strictly distinguishes admin email vs regular customer emails', () {
    expect(AdminConfig.isAdminEmail('kien087549226@gmail.com'), isTrue);
    expect(AdminConfig.isAdminEmail('  KIEN087549226@GMAIL.COM  '), isTrue);
    expect(AdminConfig.roleForEmail('kien087549226@gmail.com'), 'Admin');

    expect(AdminConfig.isAdminEmail('someoneelse@gmail.com'), isFalse);
    expect(AdminConfig.isAdminEmail('admin@gmail.com'), isFalse);
    expect(AdminConfig.isAdminEmail(''), isFalse);
    expect(AdminConfig.roleForEmail('customer@example.com'), 'Client');
  });

  testWidgets('AdminLoginWebScreen renders desktop layout and blocks non-admin emails',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const GetMaterialApp(locale: const Locale('vi'), supportedLocales: const [Locale('vi'), Locale('en')], localizationsDelegates: GlobalMaterialLocalizations.delegates, home: AdminLoginWebScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Đăng nhập quản trị'), findsOneWidget);
    expect(find.text('VELORA'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'user@gmail.com');
    await tester.enterText(find.byType(TextFormField).last, 'SomePassword123');
    await tester.tap(find.text('Đăng nhập bảng điều khiển'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Email này là tài khoản khách hàng'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin password reset dialog fits desktop and narrow viewports', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    tester.view.physicalSize = const Size(1920, 900);
    await tester.pumpWidget(const GetMaterialApp(
      locale: Locale('vi'),
      supportedLocales: [Locale('vi'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: AdminLoginWebScreen(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quên mật khẩu?'));
    await tester.pumpAndSettle();

    final dialog = find.byType(Dialog);
    // Measure the surface inside Dialog, which includes the viewport-wide alignment box.
    final surface = find.descendant(of: dialog, matching: find.byType(Material)).first;
    expect(tester.getSize(surface).width, 420);

    tester.view.physicalSize = const Size(320, 700);
    await tester.pumpAndSettle();
    final bounds = tester.getRect(surface);
    expect(bounds.left, greaterThan(0));
    expect(bounds.right, lessThan(320));
    expect(find.text('Gửi email khôi phục').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
  });

  testWidgets('All 14 portal views render with the shared mobile theme',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = Get.put(AdminWebController(repository: _FakeAdminWebRepository()));
    await controller.loadAll();

    final views = <Widget>[
      AdminDashboardView(controller: controller),
      AdminFinanceView(controller: controller),
      AdminOrdersView(controller: controller),
      AdminReturnsView(controller: controller),
      AdminSupportChatView(controller: controller),
      AdminProductsView(controller: controller),
      AdminFeaturedReelsView(controller: controller),
      AdminVouchersView(controller: controller),
      AdminBrandsView(controller: controller),
      AdminCategoriesView(controller: controller),
      AdminBannersView(controller: controller),
      AdminUsersView(controller: controller),
      AdminReviewsView(controller: controller),
      AdminNotificationsView(controller: controller),
    ];

    final untranslatedViews = <String>[];
    for (final language in ['vi', 'en']) {
      controller.isVi.value = language == 'vi';
      for (final view in views) {
        await tester.pumpWidget(GetMaterialApp(locale: Locale(language),
          supportedLocales: const [Locale('vi'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AdminTheme.light, home: Scaffold(body: view)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '${view.runtimeType} $language');
        if (language == 'en') {
          final untranslated = tester.widgetList<AdminText>(find.byType(AdminText))
              .where((text) => !text.verbatim)
              .where((text) => RegExp('[À-ỹĐđ]').hasMatch(adminTranslate(text.data, language: 'en')))
              .map((text) => text.data).toSet();
          if (untranslated.isNotEmpty) untranslatedViews.add('${view.runtimeType}: $untranslated');
        }
      }
    }
    expect(untranslatedViews, isEmpty);
  });
  testWidgets('portal status tabs keep filtering with mobile glass controls', (tester) async {
    tester.view.physicalSize = const Size(720, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = Get.put(AdminWebController(repository: _FakeAdminWebRepository()));
    await controller.loadAll();
    await tester.pumpWidget(GetMaterialApp(locale: const Locale('vi'), supportedLocales: const [Locale('vi'), Locale('en')], localizationsDelegates: GlobalMaterialLocalizations.delegates, theme: AdminTheme.light,
      home: Scaffold(body: AdminOrdersView(controller: controller))));
    await tester.pumpAndSettle();
    expect(find.byType(ShopFilterTabs), findsOneWidget);
    final allTab = tester.widget<ShopFilterTabs>(find.byType(ShopFilterTabs));
    expect(allTab.tabs.first.count, 1);
    await tester.tap(find.byWidgetPredicate((w) => w is ShopFilterTab && w.label == 'Chờ xác nhận'));
    await tester.pumpAndSettle();
    expect(tester.widget<ShopFilterTabs>(find.byType(ShopFilterTabs)).tabs[1].selected, isTrue);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byWidgetPredicate((w) => w is ShopFilterTab && w.label == 'Tất cả'));
    await tester.pumpAndSettle();
    expect(tester.widget<ShopFilterTabs>(find.byType(ShopFilterTabs)).tabs.first.selected, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('portal login remains readable on a narrow viewport', (tester) async {
    tester.view.physicalSize = const Size(600, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const GetMaterialApp(locale: const Locale('vi'), supportedLocales: const [Locale('vi'), Locale('en')], localizationsDelegates: GlobalMaterialLocalizations.delegates, home: AdminLoginWebScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Đăng nhập quản trị'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    final password = tester.widget<InputDecorator>(find.byType(InputDecorator).last);
    expect(password.decoration.floatingLabelBehavior, FloatingLabelBehavior.auto);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switching portal language keeps an unfinished notification draft', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = Get.put(AdminWebController(repository: _FakeAdminWebRepository()));
    await controller.loadAll();
    await tester.pumpWidget(GetMaterialApp(locale: const Locale('vi'),
      supportedLocales: const [Locale('vi'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AdminTheme.light, home: Builder(builder: (context) {
        Localizations.localeOf(context);
        return Scaffold(body: AdminNotificationsView(controller: controller));
      })));
    await tester.pumpAndSettle();
    final title = find.byWidgetPredicate((w) => w is TextField &&
        w.decoration?.labelText == 'Tiêu đề (Tiếng Việt) *');
    await tester.enterText(title, 'Draft stays here');
    controller.setLanguage(false);
    await tester.pumpAndSettle();
    expect(find.text('Compose notification'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is TextField &&
        w.decoration?.labelText == 'Title (Vietnamese) *'), findsOneWidget);
    expect(find.text('Draft stays here'), findsWidgets);
    controller.setLanguage(true);
    await tester.pumpAndSettle();
    expect(title, findsOneWidget);
    expect(find.text('Draft stays here'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('return review dialog localizes actions and preserves customer details', (tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = Get.put(AdminWebController(repository: _FakeAdminWebRepository()));
    await controller.loadAll();
    controller.isVi.value = false;
    await tester.pumpWidget(GetMaterialApp(locale: const Locale('en'),
      supportedLocales: const [Locale('vi'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AdminTheme.light, home: Scaffold(body: AdminReturnsView(controller: controller))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Approve collection'));
    await tester.pumpAndSettle();
    expect(find.byType(AdminWorkflowSteps), findsOneWidget);
    expect(find.text('Contact & adjustments'), findsOneWidget);
    final untranslated = tester.widgetList<AdminText>(find.byType(AdminText))
      .where((text) => !text.verbatim)
      .where((text) => RegExp('[À-ỹĐđ]').hasMatch(adminTranslate(text.data, language: 'en')))
      .map((text) => text.data).toSet();
    expect(untranslated, isEmpty);
    expect(find.textContaining('Cầu Giấy, Hà Nội'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('voucher issue buttons and switch thumbs stay visibly separate from their surfaces', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = Get.put(AdminWebController(repository: _FakeAdminWebRepository()));
    await controller.loadAll();
    final theme = AdminTheme.light;
    double contrast(Color a, Color b) {
      final first = a.computeLuminance(), second = b.computeLuminance();
      return first > second ? (first + 0.05) / (second + 0.05) : (second + 0.05) / (first + 0.05);
    }
    for (final states in [<WidgetState>{}, {WidgetState.selected},
        {WidgetState.selected, WidgetState.hovered}]) {
      expect(contrast(theme.switchTheme.thumbColor!.resolve(states)!,
        theme.switchTheme.trackColor!.resolve(states)!), greaterThanOrEqualTo(3));
    }
    final secondary = theme.textButtonTheme.style!;
    expect(secondary.backgroundColor!.resolve({})!.a, 1);
    expect(contrast(secondary.foregroundColor!.resolve({})!,
      secondary.backgroundColor!.resolve({})!), greaterThanOrEqualTo(4.5));
    await tester.pumpWidget(GetMaterialApp(locale: const Locale('vi'),
      supportedLocales: const [Locale('vi'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: theme, home: Scaffold(body: AdminVouchersView(controller: controller))));
    await tester.pumpAndSettle();
    final issueButtons = tester.widgetList<FilledButton>(find.byType(FilledButton))
      .where((button) => button.child is AdminText && (button.child as AdminText).data == 'Phát ngay').toList();
    expect(issueButtons, hasLength(3));
    for (final button in issueButtons) {
      final label = button.child as AdminText;
      final background = button.style!.backgroundColor!.resolve({})!;
      expect(contrast(label.style!.color!, background), greaterThanOrEqualTo(4.5));
    }
    for (final toggle in tester.widgetList<Switch>(find.byType(Switch))) {
      expect(toggle.activeColor, isNull);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('AdminWebShell sidebar navigates to Brands and Banners sections', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = Get.put(AdminWebController(repository: _FakeAdminWebRepository()));
    await controller.loadAll();

    await tester.pumpWidget(const GetMaterialApp(
      locale: Locale('vi'),
      supportedLocales: [Locale('vi'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: AdminWebShell(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Thương hiệu'), findsOneWidget);
    expect(find.text('Banner'), findsOneWidget);

    await tester.tap(find.text('Thương hiệu'));
    await tester.pumpAndSettle();
    expect(find.byType(AdminBrandsView), findsOneWidget);

    await tester.tap(find.text('Banner').first);
    await tester.pumpAndSettle();
    expect(find.byType(AdminBannersView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

}
