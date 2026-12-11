import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/theme.dart';
import '../core/l10n/strings.dart';
import 'messages.dart';

enum BannerKind { info, warning, danger, success }

class InfoBanner extends StatelessWidget {
  const InfoBanner(this.text, {super.key, this.kind = BannerKind.info, this.action, this.onAction, this.icon});

  final String text;
  final BannerKind kind;
  final String? action;
  final VoidCallback? onAction;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, defaultIcon) = switch (kind) {
      BannerKind.info => (Tok.infoContainer, Tok.onInfoContainer, Icons.info_outline),
      BannerKind.warning => (Tok.warningContainer, Tok.onWarningContainer, Icons.warning_amber_rounded),
      BannerKind.danger => (Tok.dangerContainer, Tok.onDangerContainer, Icons.error_outline),
      BannerKind.success => (Tok.successContainer, Tok.onSuccessContainer, Icons.check_circle_outline),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(Tok.radiusMd)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon ?? defaultIcon, color: fg, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: TextStyle(color: fg, height: 1.35))),
          if (action != null && onAction != null) ...[
            const SizedBox(width: 8),
            TextButton(onPressed: onAction, style: TextButton.styleFrom(foregroundColor: fg), child: Text(action!)),
          ],
        ]),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, this.body, this.icon = Icons.inbox_outlined, this.action, this.onAction});
  final String title;
  final String? body;
  final IconData icon;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 40, color: Tok.onSurfaceMuted),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
            if (body != null) ...[const SizedBox(height: 6), Text(body!, style: const TextStyle(color: Tok.onSurfaceMuted), textAlign: TextAlign.center)],
            if (action != null) ...[const SizedBox(height: 16), FilledButton(onPressed: onAction, child: Text(action!))],
          ]),
        ),
      );
}

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, this.error, this.onRetry, this.offline = false});
  final Object? error;
  final VoidCallback? onRetry;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final ref = error == null ? null : errorRef(error!);
    final network = error != null && errorMessage(error!) == S.t('common.networkError');
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(network || offline ? Icons.cloud_off_outlined : Icons.error_outline, size: 40, color: Tok.onSurfaceMuted),
          const SizedBox(height: 12),
          Text(network || offline ? S.t('common.offlineState.title') : S.t('common.errorState.title'),
              style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(error == null ? S.t('common.errorState.body') : errorMessage(error!),
              style: const TextStyle(color: Tok.onSurfaceMuted), textAlign: TextAlign.center),
          if (ref != null) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: ref));
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.t('common.copied'))));
              },
              icon: const Icon(Icons.copy, size: 16),
              label: Text(ref),
            ),
          ],
          if (onRetry != null) ...[const SizedBox(height: 12), FilledButton(onPressed: onRetry, child: Text(S.t('common.retry')))],
        ]),
      ),
    );
  }
}

class AccessDenied extends StatelessWidget {
  const AccessDenied({super.key, required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => EmptyState(
        icon: Icons.lock_outline,
        title: S.t('common.accessDenied.title'),
        body: S.t('common.accessDenied.body'),
        action: S.t('common.accessDenied.action'),
        onAction: onBack,
      );
}

class Loading extends StatelessWidget {
  const Loading({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: CircularProgressIndicator());
}

void showToast(BuildContext context, String message) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 4)));
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  String? body,
  required String confirm,
  String? cancel,
  bool danger = false,
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: body == null ? null : Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(cancel ?? S.t('common.cancel'))),
        FilledButton(
          style: danger ? FilledButton.styleFrom(backgroundColor: Tok.danger) : null,
          onPressed: () => Navigator.pop(c, true),
          child: Text(confirm),
        ),
      ],
    ),
  );
  return r ?? false;
}
