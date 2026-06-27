import 'package:flutter/material.dart';

import '../../data/services/api_service.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

extension LocalizationContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    super.key,
  });
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(padding: padding, child: child),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState(this.message, {super.key});
  final String message;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 56,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

class ErrorState extends StatelessWidget {
  const ErrorState(this.error, {required this.onRetry, super.key});
  final Object error;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.error_outline, size: 52, color: Colors.red),
        const SizedBox(height: 12),
        Text(localizedApiError(context, error), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: Text(context.l10n.retry),
        ),
      ],
    ),
  );
}

String? requiredText(BuildContext context, String? value) =>
    value == null || value.trim().isEmpty ? context.l10n.requiredField : null;
String? nonNegative(BuildContext context, String? value) {
  final number = num.tryParse(value ?? '');
  if (number == null) return context.l10n.validNumber;
  return number < 0 ? context.l10n.zeroOrGreater : null;
}

String? positive(BuildContext context, String? value) {
  final number = num.tryParse(value ?? '');
  if (number == null) return context.l10n.validNumber;
  return number <= 0 ? context.l10n.greaterThanZero : null;
}

void showMessage(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: error ? Colors.red.shade700 : AppColors.mint,
    ),
  );
}

String localizedApiError(BuildContext context, Object error) {
  final message = apiError(error);
  if (message == 'Request failed') return context.l10n.requestFailed;
  if (message == 'Unable to connect to the server') {
    return context.l10n.connectionFailed;
  }
  return message;
}
