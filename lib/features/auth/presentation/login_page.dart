import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/core/config/flavor_config.dart';
import 'package:mobile_flutter_core/core/error/failure.dart';
import 'package:mobile_flutter_core/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mobile_flutter_core/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile_flutter_core/features/auth/presentation/auth_controllers.dart';
import 'package:mobile_flutter_core/features/auth/presentation/auth_session.dart';
import 'package:mobile_flutter_core/l10n/l10n.dart';
import 'package:mobile_flutter_core/shared/design_system/theme_context.dart';
import 'package:mobile_flutter_core/shared/extensions/failure_message.dart';
import 'package:mobile_flutter_core/shared/forms/validators.dart';
import 'package:mobile_flutter_core/shared/layout/responsive.dart';
import 'package:mobile_flutter_core/shared/widgets/app_button.dart';
import 'package:mobile_flutter_core/shared/widgets/app_snackbar.dart';
import 'package:mobile_flutter_core/shared/widgets/app_text_field.dart';

/// Tài khoản có sẵn của dummyjson.com, chỉ hiện ở flavor không phải prod.
const _demoUsername = 'emilys';
const _demoPassword = 'emilyspass';

class LoginPage extends ConsumerStatefulWidget {
  const new({required this.onRegister, super.key});

  /// Mở màn đăng ký (router truyền vào, để feature không phụ thuộc routes).
  final VoidCallback onRegister;

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Bị đẩy về Login vì hết phiên: báo cho user biết lý do.
    final auth = ref.read(authSessionProvider);
    if (auth case Unauthenticated(reason: SessionEndReason.expired)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        AppSnackbar.show(
          context,
          message: context.l10n.errorUnauthorized,
          type: AppSnackbarType.error,
        );
      });
    }
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    TextInput.finishAutofillContext();
    await ref
        .read(loginControllerProvider.notifier)
        .submit(username: _username.text.trim(), password: _password.text);
  }

  void _fillDemo() {
    _username.text = _demoUsername;
    _password.text = _demoPassword;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final submit = ref.watch(loginControllerProvider);
    final usesEmail = ref.watch(authUsesEmailProvider);
    final social = ref.watch(socialSignInProvider);
    // Tài khoản demo chỉ có ở backend mẫu (REST dummyjson).
    final showDemo =
        !usesEmail && !ref.watch(flavorConfigProvider).flavor.isProduction;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.authLoginTitle)),
      body: SafeArea(
        child: MaxWidthBox(
          maxWidth: 480,
          child: Form(
            key: _formKey,
            child: AutofillGroup(
              child: ListView(
                padding: EdgeInsets.all(spacing.lg),
                children: [
                  Text(l10n.authLoginSubtitle, style: context.typography.body),
                  SizedBox(height: spacing.xl),
                  AppTextField(
                    controller: _username,
                    label: usesEmail ? l10n.authEmail : l10n.authUsername,
                    prefixIcon: usesEmail
                        ? Icons.email_outlined
                        : Icons.person_outline,
                    keyboardType: usesEmail
                        ? TextInputType.emailAddress
                        : TextInputType.text,
                    textInputAction: TextInputAction.next,
                    autofillHints: [
                      if (usesEmail) AutofillHints.email,
                      AutofillHints.username,
                    ],
                    validator: Validators.compose([
                      Validators.required(l10n),
                      if (usesEmail) Validators.email(l10n),
                    ]),
                  ),
                  SizedBox(height: spacing.md),
                  AppTextField(
                    controller: _password,
                    label: l10n.authPassword,
                    prefixIcon: Icons.lock_outline,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    validator: Validators.required(l10n),
                    onSubmitted: (_) => _submit(),
                  ),
                  if (submit.error case final Failure failure) ...[
                    SizedBox(height: spacing.md),
                    Text(
                      _errorMessage(failure, l10n),
                      style: context.typography.body.copyWith(
                        color: context.colorScheme.error,
                      ),
                    ),
                  ],
                  SizedBox(height: spacing.xl),
                  AppButton(
                    label: l10n.authLoginButton,
                    isLoading: submit.isLoading,
                    expand: true,
                    onPressed: _submit,
                  ),
                  if (social != null)
                    for (final provider in social.availableProviders) ...[
                      SizedBox(height: spacing.sm),
                      AppButton(
                        label: switch (provider) {
                          SocialProvider.google => l10n.authContinueWithGoogle,
                          SocialProvider.apple => l10n.authContinueWithApple,
                        },
                        icon: switch (provider) {
                          SocialProvider.google => Icons.g_mobiledata,
                          SocialProvider.apple => Icons.apple,
                        },
                        variant: AppButtonVariant.outlined,
                        expand: true,
                        onPressed: submit.isLoading
                            ? null
                            : () => ref
                                  .read(loginControllerProvider.notifier)
                                  .submitSocial(social, provider),
                      ),
                    ],
                  SizedBox(height: spacing.md),
                  // Wrap thay vì Row: màn hẹp / chữ lớn thì tự xuống dòng.
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(l10n.authNoAccount),
                      AppButton(
                        label: l10n.authRegisterTitle,
                        variant: AppButtonVariant.text,
                        onPressed: submit.isLoading ? null : widget.onRegister,
                      ),
                    ],
                  ),
                  if (showDemo) ...[
                    SizedBox(height: spacing.lg),
                    Center(
                      child: AppButton(
                        label: l10n.authDemoAccount(
                          _demoUsername,
                          _demoPassword,
                        ),
                        icon: Icons.bolt_outlined,
                        variant: AppButtonVariant.tonal,
                        onPressed: submit.isLoading ? null : _fillDemo,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Login trả 400/401 khi sai thông tin đăng nhập.
  static String _errorMessage(Failure failure, AppLocalizations l10n) {
    return switch (failure) {
      UnauthorizedFailure() ||
      ServerFailure(statusCode: 400 || 401) => l10n.authInvalidCredentials,
      _ => failure.localizedMessage(l10n),
    };
  }
}
