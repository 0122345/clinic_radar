import 'package:flutter/material.dart';

import '../core/colors.dart';
import '../core/theme.dart';
import 'buttons.dart';

class AsyncBody extends StatelessWidget {
  const AsyncBody({
    super.key,
    required this.loading,
    required this.child,
    this.error,
    this.onRetry,
    this.empty = false,
    this.emptyText = 'Nothing here yet.',
  });

  final bool loading;
  final String? error;
  final VoidCallback? onRetry;
  final bool empty;
  final String emptyText;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (loading && empty) {
      return const Center(child: CircularProgressIndicator(color: AppColors.teal));
    }
    if (error != null && empty) {
      return _Message(text: error!, onRetry: onRetry);
    }
    if (empty) return _Message(text: emptyText);
    return child;
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, style: AppText.small, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              SoftButton(label: 'Try again', onPressed: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
