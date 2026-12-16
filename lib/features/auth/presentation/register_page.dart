import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/core/error/failure.dart';
import 'package:mobile_flutter_core/features/auth/domain/entities/user.dart';
import 'package:mobile_flutter_core/features/auth/presentation/auth_controllers.dart';
import 'package:mobile_flutter_core/l10n/l10n.dart';
import 'package:mobile_flutter_core/shared/design_system/theme_context.dart';
import 'package:mobile_flutter_core/shared/extensions/failure_message.dart';
import 'package:mobile_flutter_core/shared/forms/validators.dart';
import 'package:mobile_flutter_core/shared/layout/responsive.dart';
import 'package:mobile_flutter_core/shared/widgets/app_button.dart';
import 'package:mobile_flutter_core/shared/widgets/app_snackbar.dart';
import 'package:mobile_flutter_core/shared/widgets/app_text_field.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const new({required this.onRegistered, super.key});

  /// Gọi sau khi tạo tài khoản thành công (thường là quay về Login).
  final VoidCallback onRegistered;

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  static const _minPasswordLength = 8;

  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    for (final c in [
      _firstName,
      _lastName,
      _username,
      _email,
      _password,
      _confirm,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await ref
        .read(registerControllerProvider.notifier)
        .submit(
          RegisterParams(
            firstName: _firstName.text.trim(),
            lastName: _lastName.text.trim(),
            username: _username.text.trim(),
            email: _email.text.trim(),
            password: _password.text,
          ),
        );
    if (!ok || !mounted) return;
    AppSnackbar.show(
      context,
      message: context.l10n.authRegisterSuccess,
      type: AppSnackbarType.success,
    );
    widget.onRegistered();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final submit = ref.watch(registerControllerProvider);
    final required = Validators.required(l10n);
    final gap = SizedBox(height: spacing.md);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.authRegisterTitle)),
      body: SafeArea(
        child: MaxWidthBox(
          maxWidth: 480,
          child: Form(
            key: _formKey,
            child: AutofillGroup(
              child: ListView(
                padding: EdgeInsets.all(spacing.lg),
                children: [
                  AppTextField(
                    controller: _firstName,
                    label: l10n.authFirstName,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.givenName],
                    validator: required,
                  ),
                  gap,
                  AppTextField(
                    controller: _lastName,
                    label: l10n.authLastName,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.familyName],
                    validator: required,
                  ),
                  gap,
                  AppTextField(
                    controller: _username,
                    label: l10n.authUsername,
                    prefixIcon: Icons.person_outline,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newUsername],
                    validator: required,
                  ),
                  gap,
                  AppTextField(
                    controller: _email,
                    label: l10n.authEmail,
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    validator: Validators.compose([
                      required,
                      Validators.email(l10n),
                    ]),
                  ),
                  gap,
                  AppTextField(
                    controller: _password,
                    label: l10n.authPassword,
                    prefixIcon: Icons.lock_outline,
                    obscureText: true,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
                    validator: Validators.compose([
                      required,
                      Validators.minLength(l10n, _minPasswordLength),
                    ]),
                  ),
                  gap,
                  AppTextField(
                    controller: _confirm,
                    label: l10n.authConfirmPassword,
                    prefixIcon: Icons.lock_outline,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    validator: Validators.compose([
                      required,
                      Validators.matches(l10n, () => _password.text),
                    ]),
                    onSubmitted: (_) => _submit(),
                  ),
                  if (submit.error case final Failure failure) ...[
                    gap,
                    Text(
                      failure.localizedMessage(l10n),
                      style: context.typography.body.copyWith(
                        color: context.colorScheme.error,
                      ),
                    ),
                  ],
                  SizedBox(height: spacing.xl),
                  AppButton(
                    label: l10n.authRegisterButton,
                    isLoading: submit.isLoading,
                    expand: true,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
