import 'package:fashion_business_app/admin/web/controllers/admin_web_controller.dart';
import 'package:fashion_business_app/admin/web/data/admin_web_models.dart';
import 'package:fashion_business_app/admin/web/theme/admin_theme.dart';
import 'package:fashion_business_app/admin/web/widgets/admin_product_video_preview_dialog.dart';
import 'package:fashion_business_app/features/shop/models/shipping_route_helper.dart';
import 'package:fashion_business_app/utils/constants/enums.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class AdminOrdersView extends StatefulWidget {
  const AdminOrdersView({super.key, required this.controller});

  final AdminWebController controller;

  @override
  State<AdminOrdersView> createState() => _AdminOrdersViewState();
}

class _AdminOrdersViewState extends State<AdminOrdersView> {
  OrderStatus? _selectedStatus;
  String _query = '';

  String _orderSummary(AdminOrderRecord record) {
    final items = record.order.items;
    if (items.isEmpty) return record.order.id;
    if (items.length == 1) return items.first.title;
    return '${items.first.title} ${adminTr('và')} ${adminTr('${items.length - 1} sản phẩm khác')}';
  }

  List<AdminOrderRecord> _filtered(List<AdminOrderRecord> all) {
    final q = _query.trim().toLowerCase();
    return all.where((record) {
      if (_selectedStatus != null && record.order.status != _selectedStatus) {
        return false;
      }
      if (q.isEmpty) return true;
      return record.order.id.toLowerCase().contains(q) ||
          record.customerName.toLowerCase().contains(q) ||
          record.customerEmail.toLowerCase().contains(q) ||
          record.order.paymentMethod.toLowerCase().contains(q);
    }).toList();
  }

  OrderStatus? _nextLogicalStatus(OrderStatus status) => switch (status) {
        OrderStatus.pending => OrderStatus.processing,
        OrderStatus.processing => OrderStatus.shipped,
        OrderStatus.shipped => OrderStatus.received,
        _ => null,
      };

  String _nextStepActionLabel(OrderStatus status) => switch (status) {
        OrderStatus.pending => 'Tiếp nhận đơn',
        OrderStatus.processing => 'Bàn giao vận chuyển',
        OrderStatus.shipped => 'Hoàn tất giao hàng',
        _ => '',
      };

  Future<void> _openOrderDetail(AdminOrderRecord record) async {
    OrderStatus currentStatus = record.order.status;
    DateTime deliveryDate = record.order.deliveryDate;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final meta = AdminOrderStatusMeta.of(currentStatus);
          final nextStep = _nextLogicalStatus(currentStatus);
          final stepIdx = switch (currentStatus) {
            OrderStatus.pending => 1,
            OrderStatus.processing => 2,
            OrderStatus.shipped => 3,
            OrderStatus.received => 4,
            OrderStatus.cancelled => 0,
          };

          Future<void> applyStatus(OrderStatus next) async {
            if (next == currentStatus) return;
            if (next == OrderStatus.cancelled && currentStatus != OrderStatus.pending) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: AdminText(
                    'Chỉ có thể hủy đơn khi đơn đang ở trạng thái "Chờ xác nhận". Đơn hàng đã đóng gói hoặc đang giao không thể hủy.',
                  ),
                ),
              );
              return;
            }
            setModalState(() => saving = true);
            await widget.controller.updateOrderStatus(record, next);
            setModalState(() {
              currentStatus = next;
              saving = false;
            });
          }

          return AdminDialog(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780, maxHeight: 820),
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.fromLTRB(24, 18, 16, 16),
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: AdminColors.border)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: AdminText(
                                      'Đơn hàng ${_orderSummary(record)}',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: AdminColors.ink,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  AdminBadge(
                                    label: meta.label,
                                    color: meta.color,
                                    bgColor: meta.bgColor,
                                    icon: meta.icon,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              AdminText(
                                'Khách: ${record.customerName} • Đặt ngày ${DateFormat('dd/MM/yyyy HH:mm').format(record.order.orderDate)} • ${record.order.paymentMethod}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AdminColors.inkSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                  ),

                  // Body
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 4-step Visual Order Pipeline Stepper + Next-Step Action Bar
                          AdminCard(
                            padding: const EdgeInsets.all(20),
                            color: AdminColors.surfaceMuted,
                            child:
                                Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                              if (currentStatus != OrderStatus.cancelled) ...[
                                AdminWorkflowSteps(labels: const [
                                  'Chờ xác nhận',
                                  'Đang đóng gói',
                                  'Đang vận chuyển',
                                  'Giao thành công'
                                ], currentStep: stepIdx),
                                const SizedBox(height: 20),
                              ],
                              Wrap(spacing: 10, runSpacing: 10, children: [
                                if (nextStep != null)
                                  AdminPrimaryButton(
                                    label: _nextStepActionLabel(currentStatus),
                                    icon: Iconsax.arrow_right_3,
                                    loading: saving,
                                    onPressed: () => applyStatus(nextStep),
                                  ),
                                if (currentStatus == OrderStatus.pending)
                                  OutlinedButton.icon(
                                    onPressed:
                                        saving ? null : () => applyStatus(OrderStatus.cancelled),
                                    icon: const Icon(
                                      Iconsax.close_circle,
                                      size: 16,
                                      color: AdminColors.rose,
                                    ),
                                    label: const AdminText(
                                      'Hủy đơn hàng',
                                      style: TextStyle(color: AdminColors.rose),
                                    ),
                                  ),
                              ]),
                              const SizedBox(height: 12),
                              ExpansionTile(
                                  tilePadding: EdgeInsets.zero,
                                  childrenPadding: const EdgeInsets.only(top: 12),
                                  shape: const Border(),
                                  collapsedShape: const Border(),
                                  title: const AdminText('Liên hệ & điều chỉnh',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                  children: [
                                    Wrap(spacing: 12, runSpacing: 12, children: [
                                      SizedBox(
                                        width: 220,
                                        child: DropdownButtonFormField<OrderStatus>(
                                          value: currentStatus,
                                          decoration: adminInputDecoration(
                                            label: 'Chuyển trạng thái',
                                          ),
                                          items: OrderStatus.values
                                              .where((status) =>
                                                  status != OrderStatus.cancelled ||
                                                  currentStatus == OrderStatus.pending ||
                                                  currentStatus == OrderStatus.cancelled)
                                              .map((status) {
                                            final sm = AdminOrderStatusMeta.of(status);
                                            return DropdownMenuItem(
                                              value: status,
                                              child: AdminText(
                                                sm.label,
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: sm.color,
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                          onChanged: saving
                                              ? null
                                              : (next) {
                                                  if (next != null) applyStatus(next);
                                                },
                                        ),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: saving
                                            ? null
                                            : () async {
                                                final picked = await showDatePicker(
                                                  context: context,
                                                  initialDate: deliveryDate,
                                                  firstDate: DateTime(2020),
                                                  lastDate: DateTime(2035),
                                                );
                                                if (picked != null) {
                                                  setModalState(() => saving = true);
                                                  await widget.controller
                                                      .updateOrderDeliveryDate(record, picked);
                                                  setModalState(() {
                                                    deliveryDate = picked;
                                                    saving = false;
                                                  });
                                                }
                                              },
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: AdminColors.ink,
                                          side: const BorderSide(color: AdminColors.borderStrong),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 14, vertical: 14),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(11),
                                          ),
                                        ),
                                        icon: const Icon(Iconsax.calendar, size: 17),
                                        label: AdminText(
                                          'Giao dự kiến: ${DateFormat('dd/MM/yyyy').format(deliveryDate)}',
                                          style: const TextStyle(fontSize: 12.5),
                                        ),
                                      )
                                    ])
                                  ]),
                            ]),
                          ),
                          const SizedBox(height: 18),

                          // Live Route Map from Hanoi Warehouse + Auto ETA Estimator
                          VeloraOrderTrackingMap(
                            translate: adminTr,
                            status: currentStatus,
                            address: record.order.address,
                            orderDate: record.order.orderDate,
                            deliveryDate: deliveryDate,
                            onAutoSetDeliveryDate: (autoDate) async {
                              setModalState(() => saving = true);
                              await widget.controller.updateOrderDeliveryDate(record, autoDate);
                              setModalState(() {
                                deliveryDate = autoDate;
                                saving = false;
                              });
                            },
                          ),
                          const SizedBox(height: 18),

                          // Customer & Address
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _InfoBox(
                                  title: 'Khách hàng',
                                  lines: [
                                    record.customerName,
                                    if (record.customerEmail.isNotEmpty) record.customerEmail,
                                    if ((record.customer?.phoneNumber ?? '').isNotEmpty)
                                      '${adminTr('SĐT:')} ${record.customer!.phoneNumber}',
                                  ],
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: _InfoBox(
                                  title: 'Địa chỉ giao hàng',
                                  lines: record.order.address == null
                                      ? ['Không có thông tin địa chỉ']
                                      : [
                                          record.order.address!.name,
                                          record.order.address!.phoneNumber,
                                          record.order.address.toString(),
                                        ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          const AdminText(
                            'Danh sách sản phẩm',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AdminColors.ink,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AdminColors.border),
                            ),
                            child: Column(
                              children: record.order.items.map((item) {
                                final variationText = item.selectedVariation?.entries
                                        .map((e) => '${e.key}: ${e.value}')
                                        .join(' • ') ??
                                    '';
                                final liveProduct = widget.controller.products
                                    .firstWhereOrNull((p) => p.id == item.productId);
                                final discontinued =
                                    liveProduct == null || liveProduct.isDiscontinued;
                                return Opacity(
                                  opacity: discontinued ? 0.58 : 1.0,
                                  child: ListTile(
                                    onTap: liveProduct == null
                                        ? null
                                        : () => showAdminProductAndVideoPreviewDialog(
                                              context,
                                              controller: widget.controller,
                                              product: liveProduct,
                                            ),
                                    leading: AdminImageThumb(
                                      url: item.image ?? '',
                                      width: 48,
                                      height: 48,
                                    ),
                                    title: Row(
                                      children: [
                                        Flexible(
                                          child: AdminText(
                                            item.title,
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600,
                                              decoration:
                                                  discontinued ? TextDecoration.lineThrough : null,
                                            ),
                                          ),
                                        ),
                                        if (discontinued) ...[
                                          const SizedBox(width: 8),
                                          const AdminBadge(
                                            label: 'Ngừng bán',
                                            color: AdminColors.rose,
                                            bgColor: AdminColors.roseBg,
                                          ),
                                        ],
                                      ],
                                    ),
                                    subtitle: AdminText(
                                      'SL: ${item.quantity} × ${widget.controller.formatMoney(item.price)}'
                                      '${variationText.isNotEmpty ? ' • $variationText' : ''}'
                                      '${liveProduct != null ? ' • Ấn xem chi tiết giày' : ''}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AdminColors.inkSecondary,
                                      ),
                                    ),
                                    trailing: AdminText(
                                      widget.controller.formatMoney(item.price * item.quantity),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                        color: AdminColors.ink,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Summary
                          Align(
                            alignment: Alignment.centerRight,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 320),
                              child: Column(
                                children: [
                                  if (record.order.discountAmount > 0)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          AdminText(
                                            'Giảm giá ${record.order.couponCode.isNotEmpty ? '(${record.order.couponCode})' : ''}',
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: AdminColors.inkSecondary,
                                            ),
                                          ),
                                          AdminText(
                                            '- ${widget.controller.formatMoney(record.order.discountAmount)}',
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AdminColors.emerald,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  const Divider(),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const AdminText(
                                        'Tổng thanh toán',
                                        style: TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      AdminText(
                                        widget.controller.formatMoney(record.order.totalAmount),
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                          color: AdminColors.forest,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Obx(() {
        final all = widget.controller.orders.toList();
        final filtered = _filtered(all);
        return SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Center(
              child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1440),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              AdminSectionToolbar(title: 'Đơn hàng', actions: [
                AdminSearchField(
                    hint: 'Tìm mã đơn, khách hàng...',
                    onChanged: (value) => setState(() => _query = value)),
              ]),
              const SizedBox(height: 20),
              ShopFilterTabs(tabs: [
                ShopFilterTab(
                    label: adminTr('Tất cả'),
                    count: all.length,
                    selected: _selectedStatus == null,
                    onTap: () => setState(() => _selectedStatus = null)),
                for (final status in OrderStatus.values)
                  ShopFilterTab(
                      label: adminTr(AdminOrderStatusMeta.of(status).label),
                      count: widget.controller.countOrdersByStatus(status),
                      selected: _selectedStatus == status,
                      onTap: () => setState(() => _selectedStatus = status)),
              ]),
              const SizedBox(height: 20),
              AdminCard(
                padding: EdgeInsets.zero,
                child: filtered.isEmpty
                    ? const AdminEmptyState(
                        icon: Iconsax.shopping_bag,
                        title: 'Không có đơn hàng nào phù hợp',
                        subtitle: 'Thử thay đổi bộ lọc trạng thái hoặc từ khóa tìm kiếm.')
                    : LayoutBuilder(
                        builder: (context, constraints) => SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                    minWidth:
                                        constraints.maxWidth < 1000 ? 1000 : constraints.maxWidth),
                                child: DataTable(
                                  horizontalMargin: 20,
                                  columnSpacing: 24,
                                  headingRowHeight: 48,
                                  dataRowMinHeight: 88,
                                  dataRowMaxHeight: 88,
                                  columns: const [
                                    DataColumn(label: AdminText('Đơn hàng')),
                                    DataColumn(label: AdminText('Khách hàng')),
                                    DataColumn(label: AdminText('Tổng thanh toán')),
                                    DataColumn(label: AdminText('Trạng thái')),
                                    DataColumn(label: AdminText('Thao tác')),
                                  ],
                                  rows: [
                                    for (final record in filtered)
                                      DataRow(cells: [
                                        DataCell(
                                            SizedBox(
                                                width: 285,
                                                child: Row(children: [
                                                  AdminImageThumb(
                                                      url: record.order.items.isEmpty
                                                          ? ''
                                                          : record.order.items.first.image ?? '',
                                                      width: 42,
                                                      height: 42),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                      child: Column(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment.center,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment.start,
                                                          children: [
                                                        AdminText(_orderSummary(record),
                                                            verbatim: true,
                                                            maxLines: 2,
                                                            overflow: TextOverflow.ellipsis,
                                                            style: const TextStyle(
                                                                fontSize: 13,
                                                                fontWeight: FontWeight.w600)),
                                                        const SizedBox(height: 4),
                                                        AdminText(
                                                            DateFormat('dd/MM/yyyy · HH:mm')
                                                                .format(record.order.orderDate),
                                                            style: const TextStyle(
                                                                fontSize: 11,
                                                                color: AdminColors.inkSecondary)),
                                                      ])),
                                                ])),
                                            onTap: () => _openOrderDetail(record)),
                                        DataCell(SizedBox(
                                            width: 170,
                                            child: AdminText(record.customerName,
                                                verbatim: true,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis))),
                                        DataCell(Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              AdminText(
                                                  widget.controller
                                                      .formatMoney(record.order.totalAmount),
                                                  style:
                                                      const TextStyle(fontWeight: FontWeight.w700)),
                                              const SizedBox(height: 4),
                                              AdminText(record.order.paymentMethod,
                                                  style: const TextStyle(
                                                      fontSize: 11,
                                                      color: AdminColors.inkSecondary)),
                                            ])),
                                        DataCell(AdminBadge(
                                            label:
                                                AdminOrderStatusMeta.of(record.order.status).label,
                                            color:
                                                AdminOrderStatusMeta.of(record.order.status).color,
                                            bgColor: AdminOrderStatusMeta.of(record.order.status)
                                                .bgColor)),
                                        DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
                                          if (_nextLogicalStatus(record.order.status) != null)
                                            AdminPrimaryButton(
                                                label: _nextStepActionLabel(record.order.status),
                                                onPressed: () => _openOrderDetail(record))
                                          else
                                            OutlinedButton(
                                                onPressed: () => _openOrderDetail(record),
                                                child: const AdminText('Chi tiết')),
                                          const SizedBox(width: 8),
                                          PopupMenuButton<String>(
                                              tooltip: adminTr('Thao tác khác'),
                                              icon: const Icon(Iconsax.more,
                                                  size: 20, color: AdminColors.inkSecondary),
                                              itemBuilder: (_) => const [
                                                    PopupMenuItem(
                                                        value: 'message',
                                                        child:
                                                            AdminText('Nhắn tin riêng cho khách')),
                                                    PopupMenuItem(
                                                        value: 'delete',
                                                        child: AdminText('Xóa đơn hàng',
                                                            style: TextStyle(
                                                                color: AdminColors.rose))),
                                                  ],
                                              onSelected: (action) async {
                                                if (action == 'message') {
                                                  widget.controller.openSupportChatForCustomer(
                                                      userId: record.userId,
                                                      customerName: record.customerName,
                                                      customerEmail: record.customerEmail,
                                                      orderId: record.order.id,
                                                      productTitle: record.order.itemsSummary(),
                                                      productThumbnail: record.order.items.isEmpty
                                                          ? ''
                                                          : record.order.items.first.image ?? '',
                                                      contextSummary: record.order.itemsSummary());
                                                } else {
                                                  final confirmed = await showAdminConfirmDialog(
                                                      context,
                                                      title: 'Xóa đơn hàng',
                                                      message:
                                                          'Thao tác này sẽ xóa vĩnh viễn đơn hàng khỏi lịch sử của khách hàng.');
                                                  if (confirmed)
                                                    await widget.controller.deleteOrder(record);
                                                }
                                              }),
                                        ])),
                                      ])
                                  ],
                                ),
                              ),
                            )),
              ),
            ]),
          )),
        );
      });
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AdminColors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminText(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AdminColors.inkMuted,
            ),
          ),
          const SizedBox(height: 6),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: AdminText(
                line,
                verbatim: true,
                style: const TextStyle(
                  fontSize: 13,
                  color: AdminColors.ink,
                  height: 1.4,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
