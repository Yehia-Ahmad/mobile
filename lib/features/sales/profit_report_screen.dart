import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/models/models.dart';
import '../../data/services/providers.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/common_widgets.dart';

final profitReportProvider = FutureProvider<List<Json>>((ref) async {
  final response = await ref
      .watch(apiServiceProvider)
      .get('products/profit-report');
  return extractList(response, const [
    'products',
    'report',
    'data',
  ]).map((item) => Map<String, dynamic>.from(item as Map)).toList();
});

final profitBarProvider = FutureProvider.family<Json, int>((ref, year) async {
  final response = await ref
      .watch(apiServiceProvider)
      .get('products/profit-bar', query: {'year': year});
  return extractObject(response);
});

class ProfitReportScreen extends ConsumerStatefulWidget {
  const ProfitReportScreen({super.key});
  @override
  ConsumerState<ProfitReportScreen> createState() => _ProfitReportScreenState();
}

class _ProfitReportScreenState extends ConsumerState<ProfitReportScreen> {
  int year = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final report = ref.watch(profitReportProvider);
    final bar = ref.watch(profitBarProvider(year));
    return AppShell(
      title: context.l10n.productProfitReport,
      child: ListView(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.annualProfit,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              DropdownButton<int>(
                value: year,
                items: [
                  for (
                    var value = DateTime.now().year;
                    value >= DateTime.now().year - 5;
                    value--
                  )
                    DropdownMenuItem(value: value, child: Text('$value')),
                ],
                onChanged: (value) => setState(() => year = value!),
              ),
            ],
          ),
          const SizedBox(height: 12),
          bar.when(
            loading: () => const LinearProgressIndicator(),
            error: (error, _) => Text(localizedApiError(context, error)),
            data: _profitChart,
          ),
          const SizedBox(height: 18),
          Text(
            context.l10n.products,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          report.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => ErrorState(
              error,
              onRetry: () => ref.invalidate(profitReportProvider),
            ),
            data: (rows) => rows.isEmpty
                ? EmptyState(context.l10n.noProfitData)
                : Column(children: [for (final row in rows) _reportRow(row)]),
          ),
        ],
      ),
    );
  }

  Widget _profitChart(Json data) {
    final months = extractList(data['months']);
    final max = months.fold<double>(1, (current, raw) {
      final profit = num.tryParse('${(raw as Map)['profit']}')?.toDouble() ?? 0;
      return profit > current ? profit : current;
    });
    return SectionCard(
      child: SizedBox(
        height: 210,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final raw in months)
              Expanded(
                child: Builder(
                  builder: (context) {
                    final month = Map<String, dynamic>.from(raw as Map);
                    final profit =
                        num.tryParse('${month['profit']}')?.toDouble() ?? 0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text('$profit', style: const TextStyle(fontSize: 9)),
                          Container(
                            height: 150 * profit / max,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          Text(
                            DateFormat.MMM(
                              Localizations.localeOf(context).languageCode,
                            ).format(
                              DateTime(
                                2024,
                                (month['month'] as num?)?.toInt() ?? 1,
                              ),
                            ),
                            style: const TextStyle(fontSize: 9),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _reportRow(Json row) => Card(
    child: ExpansionTile(
      title: Text('${row['productName'] ?? ''}'),
      subtitle: Text('${row['categoryName'] ?? ''}'),
      trailing: Text('${row['totalProfit'] ?? 0}'),
      children: [
        for (final raw in extractList(row['invoices']))
          Builder(
            builder: (_) {
              final invoice = Map<String, dynamic>.from(raw as Map);
              return ListTile(
                title: Text(
                  '${invoice['invoiceNumber'] ?? invoice['id'] ?? ''}',
                ),
                subtitle: Text('${invoice['sellingDate'] ?? ''}'),
                trailing: Text('${invoice['profit'] ?? 0}'),
              );
            },
          ),
      ],
    ),
  );
}
