import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/ks_screen.dart';
import '../../../../shared/widgets/link_text.dart';
import '../providers/session_provider.dart';
import '../widgets/auth_widgets.dart';

/// 06 Create Account. Create Account -> 07 Select Role.
class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _id = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _id.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  /// Skip: use the app as the demo user (stays signed in).
  void _skip() {
    ProviderScope.containerOf(
      context,
      listen: false,
    ).read(sessionProvider.notifier).skip();
    context.go(AppRoutes.dashboard);
  }

  void _create() {
    if (!_formKey.currentState!.validate()) return;
    // TODO(auth): create the account with Firebase Auth.
    ProviderScope.containerOf(
      context,
      listen: false,
    ).read(sessionProvider.notifier).signUp(name: _name.text, id: _id.text);
    context.push(AppRoutes.selectRole);
  }

  void _goToSignIn() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.signIn);
    }
  }

  @override
  Widget build(BuildContext context) {
    return KsScreen(
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(40, 0, 29, 0),
                child: AuthSkip(onTap: _skip),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 29),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 25),
                    Text('KinSign AI', style: AuthStyles.brand),
                    const SizedBox(height: 57.5),
                    Text('Create Account', style: AuthStyles.title),
                    const SizedBox(height: 9.5),
                    Text(
                      'Start your sign language journey today.',
                      style: AuthStyles.subtitle,
                    ),
                    const SizedBox(height: 56),
                    AuthField(
                      controller: _name,
                      hint: 'Full Name',
                      icon: Icons.person_outline_rounded,
                      keyboardType: TextInputType.name,
                      validator: Validators.fullName,
                      autofillHints: const [AutofillHints.name],
                    ),
                    const SizedBox(height: 21),
                    AuthField(
                      controller: _id,
                      hint: 'Email or Phone Number',
                      icon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.emailOrPhone,
                      autofillHints: const [AutofillHints.email],
                    ),
                    const SizedBox(height: 21),
                    AuthField(
                      controller: _password,
                      hint: 'Password',
                      icon: Icons.lock_outline_rounded,
                      obscure: true,
                      validator: Validators.password,
                      autofillHints: const [AutofillHints.newPassword],
                    ),
                    const SizedBox(height: 21),
                    AuthField(
                      controller: _confirm,
                      hint: 'Confirm Password',
                      icon: Icons.lock_outline_rounded,
                      obscure: true,
                      textInputAction: TextInputAction.done,
                      validator: (v) =>
                          v != _password.text ? 'Passwords do not match' : null,
                    ),
                    const SizedBox(height: 37.5),
                    AuthPrimaryButton(
                      label: 'Create Account',
                      onPressed: _create,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              const SizedBox(height: 24),
              Center(
                child: LinkText(
                  text: 'Already have an account? ',
                  link: 'Sign in',
                  onTap: _goToSignIn,
                  style: AuthStyles.footer,
                  linkStyle: AuthStyles.link,
                ),
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
    );
  }
}
