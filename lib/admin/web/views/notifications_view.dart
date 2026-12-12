import 'package:fashion_business_app/admin/web/controllers/admin_web_controller.dart';
import 'package:fashion_business_app/admin/web/theme/admin_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class AdminNotificationsView extends StatefulWidget {
  const AdminNotificationsView({super.key, required this.controller});

  final AdminWebController controller;

  @override
  State<AdminNotificationsView> createState() => _AdminNotificationsViewState();
}

class _AdminNotificationsViewState extends State<AdminNotificationsView> {
  final _formKey = GlobalKey<FormState>();
  final _titleViCtrl = TextEditingController();
  final _bodyViCtrl = TextEditingController();
  final _titleEnCtrl = TextEditingController();
  final _bodyEnCtrl = TextEditingController();

  String _audienceMode = 'all'; // 'all' | 'user'
  String? _selectedUserId;
  String _kind = 'promo'; // 'promo' | 'product' | 'order'
  String _selectedProductId = '';
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    final preselected = widget.controller.preselectedNotificationUserId.value;
    if (preselected != null && preselected.isNotEmpty) {
      _audienceMode = 'user';
      _selectedUserId = preselected;
      widget.controller.preselectedNotificationUserId.value = null;
    }
  }

  @override
  void dispose() {
    _titleViCtrl.dispose();
    _bodyViCtrl.dispose();
    _titleEnCtrl.dispose();
    _bodyEnCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    if (_audienceMode == 'user' && (_selectedUserId == null || _selectedUserId!.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: AdminText('Vui lòng chọn khách hàng nhận thông báo.')),
      );
      return;
    }
    setState(() => _sending = true);
    final ok = await widget.controller.sendNotification(
      titleVi: _titleViCtrl.text.trim(),
      bodyVi: _bodyViCtrl.text.trim(),
      titleEn: _titleEnCtrl.text.trim(),
      bodyEn: _bodyEnCtrl.text.trim(),
      kind: _kind,
      targetId: _kind == 'product' ? _selectedProductId : '',
      specificUserId: _audienceMode == 'user' ? _selectedUserId : null,
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok) {
      _titleViCtrl.clear();
      _bodyViCtrl.clear();
      _titleEnCtrl.clear();
      _bodyEnCtrl.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 1060;

    return Obx(() {
      final clients = widget.controller.clientUsers;
      final products = widget.controller.products;
      final campaigns = widget.controller.campaigns;
      final interests = widget.controller.userInterests;

      // Aggregate trending tags across AI searches
      final tagCounts = <String, int>{};
      for (final item in interests) {
        for (final b in item.interestedBrands) {
          tagCounts[b] = (tagCounts[b] ?? 0) + 1;
        }
        for (final c in item.interestedCategories) {
          tagCounts[c] = (tagCounts[c] ?? 0) + 1;
        }
      }
      final topTags = tagCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

      final interestsCard = AdminCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AdminText(
              'Nhu cầu khách hàng gần đây',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AdminColors.ink,
              ),
            ),
            if (topTags.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: topTags.take(8).map((entry) {
                  return AdminBadge(
                    label: '${entry.key} (${entry.value})',
                    color: AdminColors.forest,
                    bgColor: AdminColors.sageSoft,
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 12),
            if (interests.isEmpty)
              const AdminText(
                'Chưa có dữ liệu tương tác mới.',
                style: TextStyle(fontSize: 12.5, color: AdminColors.inkMuted),
              )
            else
              Column(
                children: interests.take(12).map((interest) {
                  final tags = [
                    ...interest.interestedCategories,
                  ].take(4).join(' · ');
                  final isVideoLike = interest.lastSource == 'video_like' ||
                      interest.lastQuery.contains('Thả tim video');
                  final isVideoComment = interest.lastSource == 'video_comment' ||
                      interest.lastQuery.contains('Bình luận video');
                  final sourceBadgeLabel = isVideoLike
                      ? 'Thả tim'
                      : isVideoComment
                          ? 'Bình luận'
                          : 'Tìm kiếm';
                  const sourceBadgeColor = Color(0xFF334155);
                  const sourceBadgeBg = AdminColors.surfaceMuted;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AdminColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AdminColors.border),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  AdminBadge(
                                    label: sourceBadgeLabel,
                                    color: sourceBadgeColor,
                                    bgColor: sourceBadgeBg,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: AdminText(
                                      '${interest.userName} (${interest.userEmail})',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AdminColors.ink,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (interest.lastQuery.isNotEmpty) ...[
                                const SizedBox(height: 5),
                                AdminText(
                                  interest.lastQuery, verbatim: true,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AdminColors.inkSecondary,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                              if (tags.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                AdminText(
                                  'Danh mục quan tâm: $tags (${interest.queryCount} tương tác)',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AdminColors.forest,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.tonalIcon(
                          onPressed: () {
                            // Find a similar product in the same category (prefer different from the watched product)
                            final similarCandidates = products.where((p) {
                              if (interest.interestedCategoryIds.contains(p.categoryId)) {
                                return true;
                              }
                              final cn = p.categoryName.toLowerCase();
                              return interest.interestedCategories
                                  .any((c) => c.toLowerCase() == cn);
                            }).toList();
                            final matched = similarCandidates.firstWhereOrNull(
                                  (p) => p.id != interest.lastProductId,
                                ) ??
                                similarCandidates.firstOrNull ??
                                products.firstOrNull;

                            setState(() {
                              _audienceMode = 'user';
                              _selectedUserId = interest.userId;
                              _kind = matched != null ? 'product' : 'promo';
                              _selectedProductId = matched?.id ?? '';
                              final topic = tags.isNotEmpty ? tags : 'VELORA';
                              final refTitle = interest.lastProductTitle.isNotEmpty
                                  ? interest.lastProductTitle
                                  : topic;
                              _titleViCtrl.text = matched != null
                                  ? 'Gợi ý tương tự $refTitle: ${matched.title}'
                                  : 'VELORA vừa lên kệ mẫu mới dòng $topic!';
                              _bodyViCtrl.text = matched != null
                                  ? 'Thấy bạn vừa yêu thích video $refTitle — mẫu ${matched.title} cùng dòng $topic đang có ưu đãi cực tốt. Chạm để xem ngay!'
                                  : 'Gợi ý dành riêng cho bạn dựa trên video bạn vừa thả tim tại VELORA.';
                            });
                          },
                          icon: const Icon(Iconsax.flash_1, size: 15),
                          label: const AdminText('Tung sản phẩm tương tự', style: TextStyle(fontSize: 12)),
                          style: FilledButton.styleFrom(
                            backgroundColor: AdminColors.sageSoft,
                            foregroundColor: AdminColors.forest,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      );

      final composerCard = AdminCard(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AdminText(
                'Soạn thông báo',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AdminColors.ink,
                ),
              ),
              const SizedBox(height: 16),

              // Audience
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _audienceMode,
                      isExpanded: true,
                      decoration: adminInputDecoration(label: 'Đối tượng nhận'),
                      items: [
                        DropdownMenuItem(
                          value: 'all',
                          child: AdminText('Tất cả khách hàng (${clients.length})'),
                        ),
                        const DropdownMenuItem(
                          value: 'user',
                          child: AdminText('Một khách hàng cụ thể'),
                        ),
                      ],
                      onChanged: (v) => setState(() {
                        _audienceMode = v ?? 'all';
                        if (_audienceMode == 'user' &&
                            _selectedUserId == null &&
                            clients.isNotEmpty) {
                          _selectedUserId = clients.first.id;
                        }
                      }),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _kind,
                      isExpanded: true,
                      decoration: adminInputDecoration(label: 'Loại thông báo'),
                      items: const [
                        DropdownMenuItem(value: 'promo', child: AdminText('Khuyến mãi / Tin tức')),
                        DropdownMenuItem(
                            value: 'product', child: AdminText('Sản phẩm mới (Mở trang SP)')),
                        DropdownMenuItem(value: 'order', child: AdminText('Cập nhật đơn hàng')),
                      ],
                      onChanged: (v) => setState(() => _kind = v ?? 'promo'),
                    ),
                  ),
                ],
              ),

              if (_audienceMode == 'user') ...[
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: clients.any((c) => c.id == _selectedUserId)
                      ? _selectedUserId
                      : null,
                  isExpanded: true,
                  decoration: adminInputDecoration(label: 'Chọn khách hàng'),
                  items: clients
                      .map((c) => DropdownMenuItem(
                            value: c.id,
                            child: AdminText(
                              '${c.fullName.trim().isNotEmpty ? c.fullName : c.username} (${c.email})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedUserId = v),
                ),
              ],

              if (_kind == 'product') ...[
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: products.any((p) => p.id == _selectedProductId)
                      ? _selectedProductId
                      : '',
                  isExpanded: true,
                  decoration: adminInputDecoration(
                    label: 'Liên kết tới sản phẩm (khi khách nhấn vào thông báo)',
                  ),
                  items: [
                    const DropdownMenuItem(value: '', child: AdminText('— Chọn sản phẩm —')),
                    ...products.map((p) => DropdownMenuItem(
                          value: p.id,
                          child: AdminText(p.title, verbatim: true, overflow: TextOverflow.ellipsis),
                        )),
                  ],
                  onChanged: (v) => setState(() => _selectedProductId = v ?? ''),
                ),
              ],

              const SizedBox(height: 14),
              TextFormField(
                controller: _titleViCtrl,
                onChanged: (_) => setState(() {}),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Vui lòng nhập tiêu đề tiếng Việt' : null,
                decoration: adminInputDecoration(
                  label: 'Tiêu đề (Tiếng Việt) *',
                  hint: 'Ví dụ: Flash Sale cuối tuần — Giảm 20% toàn bộ Nike',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _bodyViCtrl,
                onChanged: (_) => setState(() {}),
                maxLines: 3,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Vui lòng nhập nội dung thông báo' : null,
                decoration: adminInputDecoration(
                  label: 'Nội dung (Tiếng Việt) *',
                  hint: 'Nhập nội dung chi tiết muốn gửi tới khách hàng...',
                ),
              ),
              const SizedBox(height: 14),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: const AdminText(
                  'Bản dịch Tiếng Anh (tùy chọn — tự động dùng bản Tiếng Việt nếu bỏ trống)',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AdminColors.inkSecondary,
                  ),
                ),
                children: [
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _titleEnCtrl,
                    decoration: adminInputDecoration(
                      label: 'Title (English)',
                      hint: 'Weekend Flash Sale — 20% off all Nike',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _bodyEnCtrl,
                    maxLines: 2,
                    decoration: adminInputDecoration(
                      label: 'Body (English)',
                      hint: 'Shop your favorite pairs before Sunday midnight.',
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
              const SizedBox(height: 16),

              // Live preview box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AdminColors.forestDark,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AdminColors.sage.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        _kind == 'product'
                            ? Iconsax.shopping_bag
                            : _kind == 'order'
                                ? Iconsax.truck_fast
                                : Iconsax.notification_bing,
                        color: AdminColors.sage,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AdminText(
                            'XEM TRƯỚC TRÊN APP KHÁCH HÀNG',
                            style: TextStyle(
                              fontSize: 10,
                              letterSpacing: 1.1,
                              color: AdminColors.sage,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          AdminText(
                            _titleViCtrl.text.trim().isNotEmpty
                                ? _titleViCtrl.text.trim()
                                : 'Tiêu đề thông báo sẽ hiện ở đây',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          AdminText(
                            _bodyViCtrl.text.trim().isNotEmpty
                                ? _bodyViCtrl.text.trim()
                                : 'Nội dung chi tiết thông báo...',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: AdminPrimaryButton(
                  label: _audienceMode == 'all'
                      ? 'Gửi tới tất cả khách hàng (${clients.length})'
                      : 'Gửi thông báo ngay',
                  icon: Iconsax.send_2,
                  loading: _sending,
                  onPressed: _send,
                ),
              ),
            ],
          ),
        ),
      );

      final historyCard = Column(
        children: [
          AdminCard(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AdminColors.sageSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Iconsax.mobile, color: AdminColors.forest, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AdminText(
                        '${widget.controller.pushDeviceCount.value} thiết bị đăng ký FCM Push',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AdminColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      AdminText(
                        '${clients.length} tài khoản khách hàng nhận thông báo trong hộp thư In-App ngay lập tức.',
                        style: const TextStyle(fontSize: 12, color: AdminColors.inkSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AdminCard(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AdminText(
                  'Lịch sử đã gửi (${campaigns.length})',
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AdminColors.ink,
                  ),
                ),
                const SizedBox(height: 12),
                if (campaigns.isEmpty)
                  const AdminEmptyState(
                    icon: Iconsax.notification_bing,
                    title: 'Chưa có chiến dịch nào',
                    subtitle: 'Các thông báo bạn gửi từ trang quản trị sẽ được lưu lịch sử tại đây.',
                  )
                else
                  Column(
                    children: campaigns.map((c) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AdminColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AdminColors.border),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      AdminText(
                                        c.titleVi, verbatim: true,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: AdminColors.ink,
                                        ),
                                      ),
                                      AdminBadge(
                                        label: '${c.recipientCount} người nhận',
                                        color: AdminColors.forest,
                                        bgColor: AdminColors.sageSoft,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  AdminText(
                                    c.bodyVi, verbatim: true,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AdminColors.inkSecondary,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  AdminText(
                                    '${c.audienceLabel}'
                                    '${c.createdAt != null ? ' • ${DateFormat('dd/MM/yyyy HH:mm').format(c.createdAt!)}' : ''}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AdminColors.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: adminTrNullable('Xóa lịch sử'),
                              onPressed: () => widget.controller.deleteCampaignLog(c),
                              icon: const Icon(Iconsax.trash,
                                  size: 16, color: AdminColors.inkMuted),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
        ],
      );

      return SingleChildScrollView(
        padding: EdgeInsets.all(width < 700 ? 16 : 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AdminSectionToolbar(
                  title: 'Thông báo',
                ),
                const SizedBox(height: 18),
                interestsCard,
                const SizedBox(height: 20),
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 11, child: composerCard),
                      const SizedBox(width: 20),
                      Expanded(flex: 10, child: historyCard),
                    ],
                  )
                else ...[
                  composerCard,
                  const SizedBox(height: 18),
                  historyCard,
                ],
              ],
            ),
          ),
        ),
      );
    });
  }
}
