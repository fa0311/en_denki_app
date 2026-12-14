import 'package:en_denki/app_info.dart';
import 'package:en_denki/data/en_denki_client.dart';
import 'package:en_denki/data/models.dart';
import 'package:en_denki/providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class LoginPage extends HookConsumerWidget {
  const new({super.key});

  static final Uri _forgotUri = Uri.parse('${EnDenkiClient.baseUrl}/forgot');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final id = useTextEditingController();
    final password = useTextEditingController();
    final obscure = useState(true);
    final busy = useState(false);
    final errorMessage = useState<String?>(null);

    Future<void> submit() async {
      if (busy.value || !formKey.currentState!.validate()) return;
      FocusScope.of(context).unfocus();
      busy.value = true;
      errorMessage.value = null;
      try {
        await ref.read(authProvider.notifier).login(Credentials(customerId: id.text.trim(), password: password.text));
        TextInput.finishAutofillContext();
        // 成功するとルーターがホームへ切り替える。
      } on EnDenkiException catch (e) {
        if (context.mounted) errorMessage.value = e.toString();
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        child: Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: Icon(
                            Icons.bolt_rounded,
                            size: 56,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const Gap(24),
                      Text(
                        appName,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Gap(8),
                      Text(
                        'enひかり電気のお客様IDでログイン',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const Gap(32),
                      TextFormField(
                        controller: id,
                        enabled: !busy.value,
                        autocorrect: false,
                        enableSuggestions: false,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.username],
                        decoration: const InputDecoration(
                          labelText: 'お客様ID',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        validator: (value) => (value ?? '').trim().isEmpty ? 'お客様IDを入力してください' : null,
                      ),
                      const Gap(16),
                      TextFormField(
                        controller: password,
                        enabled: !busy.value,
                        obscureText: obscure.value,
                        autocorrect: false,
                        enableSuggestions: false,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        onFieldSubmitted: (_) => submit(),
                        decoration: InputDecoration(
                          labelText: 'パスワード',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            tooltip: obscure.value ? 'パスワードを表示' : 'パスワードを隠す',
                            icon: Icon(
                              obscure.value ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            ),
                            onPressed: () => obscure.value = !obscure.value,
                          ),
                        ),
                        validator: (value) => (value ?? '').isEmpty ? 'パスワードを入力してください' : null,
                      ),
                      if (errorMessage.value case final error?) ...[
                        const Gap(16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              size: 20,
                              color: scheme.error,
                            ),
                            const Gap(8),
                            Expanded(
                              child: Text(
                                error,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const Gap(24),
                      FilledButton(
                        onPressed: busy.value ? null : submit,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                        ),
                        child: busy.value
                            ? const SizedBox.square(
                                dimension: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                ),
                              )
                            : const Text('ログイン'),
                      ),
                      const Gap(8),
                      TextButton(
                        onPressed: () => launchUrl(
                          _forgotUri,
                          mode: LaunchMode.externalApplication,
                        ),
                        child: const Text('パスワードをお忘れの方'),
                      ),
                      const Gap(24),
                      Text(
                        'ログイン情報はこの端末内に暗号化して保存され、'
                        'enhikari.jp 以外には送信されません。\n'
                        'このアプリは株式会社縁人とは関係のない非公式アプリです。',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
