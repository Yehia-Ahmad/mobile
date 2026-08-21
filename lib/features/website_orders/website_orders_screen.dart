import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/models.dart';
import '../../data/services/providers.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/common_widgets.dart';

class WebsiteOrdersScreen extends ConsumerStatefulWidget {
  const WebsiteOrdersScreen({super.key});

  @override
  ConsumerState<WebsiteOrdersScreen> createState() =>
      _WebsiteOrdersScreenState();
}

class _WebsiteOrdersScreenState extends ConsumerState<WebsiteOrdersScreen> {
  static const _limit = 10;
  static const _tabs = ['all', 'pending', 'accepted', 'refunded'];

  final _scrollController = ScrollController();
  final _orders = <Json>[];
  var _status = 'all';
  var _page = 1;
  var _hasNextPage = false;
  var _loading = true;
  var _loadingMore = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadMoreWhenNearBottom);
    _loadFirstPage();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_loadMoreWhenNearBottom)
      ..dispose();
    super.dispose();
  }

  Future<void> _loadFirstPage() async {
    setState(() {
      _orders.clear();
      _page = 1;
      _hasNextPage = false;
      _loading = true;
      _loadingMore = false;
      _error = null;
    });
    try {
      final page = await ref
          .read(apiServiceProvider)
          .websiteOrders(status: _status, page: 1, limit: _limit);
      if (!mounted) return;
      setState(() {
        _orders.addAll(page.items);
        _page = page.page;
        _hasNextPage = page.hasNextPage;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _loadNextPage() async {
    if (_loading || _loadingMore || !_hasNextPage) return;
    setState(() {
      _loadingMore = true;
      _error = null;
    });
    try {
      final page = await ref
          .read(apiServiceProvider)
          .websiteOrders(status: _status, page: _page + 1, limit: _limit);
      if (!mounted) return;
      setState(() {
        _orders.addAll(page.items);
        _page = page.page;
        _hasNextPage = page.hasNextPage;
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loadingMore = false;
      });
    }
  }

  void _loadMoreWhenNearBottom() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.extentAfter < 260) _loadNextPage();
  }

  @override
  Widget build(BuildContext context) => AppShell(
    title: _label(context, 'طلبات الموقع', 'Website orders'),
    actions: [
      IconButton(
        tooltip: _label(context, 'تحديث', 'Refresh'),
        onPressed: _loadFirstPage,
        icon: const Icon(Icons.refresh),
      ),
    ],
    child: Column(
      children: [
        SegmentedButton<String>(
          segments: [
            for (final tab in _tabs)
              ButtonSegment(
                value: tab,
                icon: Icon(_statusIcon(tab)),
                label: Text(_statusLabel(context, tab)),
              ),
          ],
          selected: {_status},
          onSelectionChanged: (values) {
            setState(() => _status = values.first);
            _loadFirstPage();
          },
        ),
        const SizedBox(height: 14),
        Expanded(child: _body(context)),
      ],
    ),
  );

  Widget _body(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null && _orders.isEmpty) {
      return ErrorState(_error!, onRetry: _loadFirstPage);
    }
    if (_orders.isEmpty) {
      return EmptyState(_label(context, 'لا توجد طلبات', 'No website orders'));
    }
    final hasFooter =
        _hasNextPage || _loadingMore || (_error != null && _orders.isNotEmpty);
    return ListView.builder(
      controller: _scrollController,
      itemCount: _orders.length + (hasFooter ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= _orders.length) {
          return _PaginationFooter(error: _error, onRetry: _loadNextPage);
        }
        final order = _orders[index];
        return _WebsiteOrderCard(
          order: order,
          onConfirm: () => _confirm(order),
          onRefund: () => _refund(order),
        );
      },
    );
  }

  Future<void> _confirm(Json order) async {
    final id = _id(order);
    if (id.isEmpty) return;
    try {
      await ref.read(apiServiceProvider).post('website-orders/$id/confirm', {
        'confirmInsufficientInventory': true,
      });
      await _loadFirstPage();
      if (mounted) {
        showMessage(
          context,
          _label(context, 'تم تأكيد الطلب', 'Website order confirmed'),
        );
      }
    } catch (e) {
      if (mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
    }
  }

  Future<void> _refund(Json order) async {
    final id = _id(order);
    if (id.isEmpty) return;
    final note = await _refundNote();
    if (note == null || !mounted) return;
    try {
      await ref.read(apiServiceProvider).post('website-orders/$id/refund', {
        'note': note,
      });
      await _loadFirstPage();
      if (mounted) {
        showMessage(
          context,
          _label(context, 'تم رد الطلب', 'Website order refunded'),
        );
      }
    } catch (e) {
      if (mounted) {
        showMessage(context, localizedApiError(context, e), error: true);
      }
    }
  }

  Future<String?> _refundNote() {
    final controller = TextEditingController(
      text: _label(
        context,
        'تم إلغاء طلب الموقع بواسطة العميل',
        'Customer cancelled website order',
      ),
    );
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_label(context, 'رد الطلب', 'Refund order')),
        content: TextField(
          controller: controller,
          minLines: 2,
          maxLines: 4,
          decoration: InputDecoration(
            labelText: _label(context, 'ملاحظة', 'Note'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(_label(context, 'رد', 'Refund')),
          ),
        ],
      ),
    );
  }
}

class _WebsiteOrderCard extends StatelessWidget {
  const _WebsiteOrderCard({
    required this.order,
    required this.onConfirm,
    required this.onRefund,
  });

  final Json order;
  final VoidCallback onConfirm;
  final VoidCallback onRefund;

  @override
  Widget build(BuildContext context) {
    final status = _text(order['status'], fallback: 'pending');
    final items = extractList(order['items']);
    final total = _money(
      order['totalPrice'] ??
          order['totalAmount'] ??
          order['invoiceTotal'] ??
          order['total'],
    );
    return Card(
      child: ExpansionTile(
        leading: CircleAvatar(child: Icon(_statusIcon(status))),
        title: Text(_text(order['customerName'] ?? order['name'])),
        subtitle: Text(
          '${_statusLabel(context, status)} • ${_date(_orderDate(order))}',
        ),
        trailing: Text(total),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DetailGrid(
                  rows: [
                    (_label(context, 'رقم الطلب', 'Order ID'), _id(order)),
                    (
                      context.l10n.customerName,
                      order['customerName'] ?? order['name'],
                    ),
                    (
                      context.l10n.customerPhone,
                      order['customerPhone'] ?? order['phone'],
                    ),
                    (
                      _label(context, 'طريقة الدفع', 'Payment method'),
                      _paymentMethodLabel(context, order['paymentMethod']),
                    ),
                    (context.l10n.government, order['government']),
                    (
                      _label(context, 'عنوان الشحن', 'Shipping location'),
                      order['shippingLocation'] ?? order['address'],
                    ),
                    (context.l10n.shippingFees, _money(order['shippingFees'])),
                    (
                      context.l10n.discountAmount,
                      _money(order['discountAmount']),
                    ),
                    (context.l10n.invoiceTotal, total),
                    (
                      _label(context, 'رقم الفاتورة', 'Invoice ID'),
                      order['sellingId'] ??
                          order['sellingInvoiceId'] ??
                          order['invoiceId'] ??
                          order['invoice']?['_id'],
                    ),
                    (
                      _label(context, 'تاريخ الرد', 'Refunded at'),
                      _date(order['refundedAt']),
                    ),
                    (
                      _label(context, 'ملاحظة', 'Note'),
                      order['note'] ?? order['refundNote'],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _SectionTitle(
                  icon: Icons.inventory_2_outlined,
                  title: '${context.l10n.invoiceItems} (${items.length})',
                ),
                const SizedBox(height: 8),
                if (items.isEmpty)
                  Text(context.l10n.addAtLeastOneProduct)
                else
                  for (final raw in items)
                    _OrderItemCard(item: Map<String, dynamic>.from(raw as Map)),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (status == 'pending')
                      FilledButton.icon(
                        onPressed: onConfirm,
                        icon: const Icon(Icons.check_circle_outline),
                        label: Text(_label(context, 'تأكيد', 'Confirm')),
                      ),
                    if (status != 'refunded')
                      OutlinedButton.icon(
                        onPressed: onRefund,
                        icon: const Icon(Icons.assignment_return_outlined),
                        label: Text(_label(context, 'رد', 'Refund')),
                      ),
                    OutlinedButton.icon(
                      onPressed: () => _showTransferDialog(context, order),
                      icon: const Icon(Icons.receipt_long_outlined),
                      label: Text(_label(context, 'التحويل', 'Transfer')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _showTransferDialog(BuildContext context, Json order) {
  final phone = _text(_transferPhone(order), fallback: '');
  final image = _text(_transferImage(order), fallback: '');
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(_label(context, 'بيانات التحويل', 'Transfer details')),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _DetailTile(
                label: _label(context, 'رقم التحويل', 'Transfer phone'),
                value: phone.isEmpty ? '-' : phone,
              ),
              const SizedBox(height: 16),
              _SectionTitle(
                icon: Icons.image_outlined,
                title: _label(context, 'صورة التحويل', 'Transfer image'),
              ),
              const SizedBox(height: 8),
              _TransferImagePreview(source: image),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(_label(context, 'إغلاق', 'Close')),
        ),
      ],
    ),
  );
}

class _TransferImagePreview extends StatelessWidget {
  const _TransferImagePreview({required this.source});

  final String source;

  @override
  Widget build(BuildContext context) {
    if (source.isEmpty) {
      return const _MissingTransferImage();
    }
    try {
      if (source.startsWith('data:')) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.memory(
            base64Decode(source.split(',').last),
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const _MissingTransferImage(),
          ),
        );
      }
      if (source.startsWith('http')) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            source,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const _MissingTransferImage(),
          ),
        );
      }
    } catch (_) {}
    return const _MissingTransferImage();
  }
}

class _MissingTransferImage extends StatelessWidget {
  const _MissingTransferImage();

  @override
  Widget build(BuildContext context) => Container(
    height: 220,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      border: Border.all(color: Theme.of(context).dividerColor),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.image_not_supported_outlined, size: 42),
        const SizedBox(height: 8),
        Text(_label(context, 'لا توجد صورة تحويل', 'No transfer image')),
      ],
    ),
  );
}

class _OrderItemCard extends StatelessWidget {
  const _OrderItemCard({required this.item});

  final Json item;

  @override
  Widget build(BuildContext context) => _SubCard(
    title: _text(item['productName'] ?? item['name']),
    subtitle:
        '${context.l10n.code}: ${_text(item['productCode'] ?? item['code'])}',
    rows: [
      (context.l10n.category, item['categoryName']),
      (
        context.l10n.quantity,
        item['quantity'] ?? item['productQuantity'] ?? item['productQuentity'],
      ),
      (
        context.l10n.price,
        _money(
          item['unitPrice'] ?? item['price'] ?? item['productPricePerEach'],
        ),
      ),
      (
        _label(context, 'الإجمالي', 'Line total'),
        _money(item['totalPrice'] ?? item['total']),
      ),
      (_label(context, 'رقم المنتج', 'Product ID'), item['productId']),
      (_label(context, 'رقم العنصر', 'Item ID'), item['_id']),
    ],
  );
}

class _PaginationFooter extends StatelessWidget {
  const _PaginationFooter({required this.error, required this.onRetry});

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (error == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            localizedApiError(context, error!),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(context.l10n.retry),
          ),
        ],
      ),
    );
  }
}

class _SubCard extends StatelessWidget {
  const _SubCard({required this.title, required this.rows, this.subtitle});

  final String title;
  final String? subtitle;
  final List<(String, dynamic)> rows;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      border: Border.all(color: Theme.of(context).dividerColor),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
        ],
        const SizedBox(height: 8),
        _DetailGrid(rows: rows),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 18),
      const SizedBox(width: 8),
      Text(title, style: Theme.of(context).textTheme.titleMedium),
    ],
  );
}

class _DetailGrid extends StatelessWidget {
  const _DetailGrid({required this.rows});

  final List<(String, dynamic)> rows;

  @override
  Widget build(BuildContext context) {
    final visibleRows = rows
        .where((row) => _text(row.$2, fallback: '').isNotEmpty)
        .toList();
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 620;
        final itemWidth = wide
            ? (constraints.maxWidth - 12) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            for (final row in visibleRows)
              SizedBox(
                width: itemWidth,
                child: _DetailTile(label: row.$1, value: _text(row.$2)),
              ),
          ],
        );
      },
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelSmall),
      const SizedBox(height: 2),
      SelectableText(value, style: Theme.of(context).textTheme.bodyMedium),
    ],
  );
}

String _id(Json order) => _text(order['_id'] ?? order['id'], fallback: '');

dynamic _transferPhone(Json order) =>
    order['transferPhone'] ??
    _nestedValue(order['payment'], 'transferPhone') ??
    _nestedValue(order['transfer'], 'phone');

dynamic _transferImage(Json order) =>
    order['transferImage'] ??
    _nestedValue(order['payment'], 'transferImage') ??
    _nestedValue(order['transfer'], 'image');

dynamic _nestedValue(dynamic source, String key) =>
    source is Map ? source[key] : null;

dynamic _orderDate(Json order) =>
    order['createdAt'] ?? order['orderDate'] ?? order['sellingDate'];

String _label(BuildContext context, String ar, String en) =>
    Localizations.localeOf(context).languageCode == 'ar' ? ar : en;

String _statusLabel(BuildContext context, String value) => switch (value) {
  'all' => _label(context, 'الكل', 'All'),
  'pending' => _label(context, 'قيد الانتظار', 'Pending'),
  'accepted' => _label(context, 'مقبول', 'Accepted'),
  'refunded' => _label(context, 'مرتجع', 'Refunded'),
  _ => value,
};

String _paymentMethodLabel(BuildContext context, dynamic value) =>
    switch (_text(value, fallback: '').toLowerCase()) {
      'cash' => _label(context, 'كاش', 'Cash'),
      'wallet' => _label(context, 'محفظة', 'Wallet'),
      'instapay' => 'Instapay',
      final method when method.isNotEmpty => _text(value),
      _ => '',
    };

IconData _statusIcon(String value) => switch (value) {
  'pending' => Icons.hourglass_empty,
  'accepted' => Icons.check_circle_outline,
  'refunded' => Icons.assignment_return_outlined,
  _ => Icons.list_alt_outlined,
};

String _text(dynamic value, {String fallback = '-'}) {
  if (value == null) return fallback;
  final text = value.toString();
  return text.isEmpty || text == 'null' ? fallback : text;
}

String _money(dynamic value) {
  final number = num.tryParse('${value ?? ''}');
  if (number == null) return _text(value);
  return number.toStringAsFixed(number.truncateToDouble() == number ? 0 : 2);
}

String _date(dynamic value) {
  final text = _text(value, fallback: '');
  if (text.isEmpty) return '-';
  final date = DateTime.tryParse(text);
  if (date == null) return text;
  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
