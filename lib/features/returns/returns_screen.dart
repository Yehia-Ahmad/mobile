import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/models.dart';
import '../../data/services/providers.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/common_widgets.dart';

class ReturnsScreen extends ConsumerStatefulWidget {
  const ReturnsScreen({super.key});
  @override
  ConsumerState<ReturnsScreen> createState() => _ReturnsScreenState();
}

class _ReturnsScreenState extends ConsumerState<ReturnsScreen> {
  String? type;
  @override
  Widget build(BuildContext context) {
    final data = FutureProvider<List<ReturnLog>>((ref) => ref.watch(apiServiceProvider).returns(type: type));
    final returns = ref.watch(data);
    return AppShell(title: _label(context, 'Returns', 'المرتجعات'), actions: [DropdownButton<String?>(value: type, underline: const SizedBox.shrink(), items: [DropdownMenuItem(value: null, child: Text(_label(context, 'All', 'الكل'))), DropdownMenuItem(value: 'cash', child: Text(_label(context, 'Cash', 'نقدي'))), DropdownMenuItem(value: 'credit', child: Text(_label(context, 'Credit', 'آجل')))], onChanged: (v) => setState(() => type = v))], child: returns.when(loading: () => const Center(child: CircularProgressIndicator()), error: (e, _) => ErrorState(e, onRetry: () => ref.invalidate(data)), data: (items) { if (items.isEmpty) return EmptyState(_label(context, 'No returns found', 'لا توجد مرتجعات')); final total = items.fold<double>(0, (sum, item) => sum + item.amount); return Column(children: [SectionCard(child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [ _metric(context, _label(context, 'Returns', 'المرتجعات'), '${items.length}'), _metric(context, _label(context, 'Returned amount', 'قيمة المرتجع'), total.toStringAsFixed(2)) ])), const SizedBox(height: 14), Expanded(child: ListView.separated(itemCount: items.length, separatorBuilder: (_, _) => const SizedBox(height: 8), itemBuilder: (_, i) => _card(context, items[i])))]); }));
  }

  Widget _card(BuildContext context, ReturnLog item) => Card(child: ExpansionTile(title: Text(item.invoiceNumber), subtitle: Text('${item.customerName} • ${item.returnDate}'), trailing: Text(item.amount.toStringAsFixed(2)), children: [ListTile(leading: Icon(item.type == 'credit' ? Icons.credit_score : Icons.payments_outlined), title: Text('${item.itemsCount} ${_label(context, 'items', 'عناصر')}'), subtitle: Text('${item.customerPhone}\n${item.note}'))]));
  Widget _metric(BuildContext context, String label, String value) => Column(children: [Text(label), const SizedBox(height: 6), Text(value, style: Theme.of(context).textTheme.titleLarge)]);
  String _label(BuildContext context, String en, String ar) => Localizations.localeOf(context).languageCode == 'ar' ? ar : en;
}
