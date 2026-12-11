import 'package:flutter/material.dart';

import '../kasir_umkm/app/theme.dart';
import '../kasir_umkm/core/l10n/strings.dart';
import '../kasir_umkm/ui/widgets.dart';

class LoginTemplate extends StatefulWidget {
  const LoginTemplate({super.key, required this.onSignedIn, this.error});
  final VoidCallback onSignedIn;

  final String? error;

  @override
  State<LoginTemplate> createState() => _LoginTemplateState();
}

class _LoginTemplateState extends State<LoginTemplate> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  int _days = 7;
  bool _show = false;
  bool _empty = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_username.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _empty = true);
      return;
    }
    widget.onSignedIn();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Tok.gutter),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(S.t('app.name'), textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Tok.onSurfaceMuted)),
                  const SizedBox(height: 8),
                  Text(S.t('auth.login.title'), style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 16),
                  if (widget.error != null) ...[InfoBanner(widget.error!, kind: BannerKind.danger), const SizedBox(height: 12)],
                  if (_empty) ...[InfoBanner(S.t('auth.login.fieldsRequired'), kind: BannerKind.danger), const SizedBox(height: 12)],
                  TextField(controller: _username, textInputAction: TextInputAction.next, decoration: InputDecoration(labelText: S.t('auth.login.identifier'))),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _password,
                    obscureText: !_show,
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: S.t('auth.login.password'),
                      suffixIcon: IconButton(
                        tooltip: S.t('auth.login.showPassword'),
                        icon: Icon(_show ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                        onPressed: () => setState(() => _show = !_show),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(S.t('auth.login.durationLabel'), style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 8),
                  SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: [for (final d in const [1, 7, 14, 30]) ButtonSegment(value: d, label: Text(S.t('auth.login.days', {'count': d})))],
                    selected: {_days},
                    onSelectionChanged: (v) => setState(() => _days = v.first),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(onPressed: _submit, child: Text(S.t('auth.login.submit'))),
                  const SizedBox(height: 12),
                  Text(S.t('auth.login.forgot'), textAlign: TextAlign.center, style: const TextStyle(color: Tok.onSurfaceMuted)),
                ]),
              ),
            ),
          ),
        ),
      );
}
