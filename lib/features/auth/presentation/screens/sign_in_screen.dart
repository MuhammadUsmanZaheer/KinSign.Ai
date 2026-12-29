import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/ks_screen.dart';
import '../../../../shared/widgets/link_text.dart';
import '../providers/session_provider.dart';
import '../widgets/auth_widgets.dart';

/// 05 Sign In.
/// Forgot Password? -> 24 Forgot Password. Sign up -> 06 Create Account.
/// Sign In -> 08 Dashboard (Flow 2).
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _id.dispose();
    _password.dispose();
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

  void _signIn() {
    if (!_formKey.currentState!.validate()) return;
    // TODO(auth): sign in with Firebase Auth, then route by the user's role.
    ProviderScope.containerOf(
      context,
      listen: false,
    ).read(sessionProvider.notifier).signIn(_id.text);
    context.go(AppRoutes.dashboard);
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
                padding: const EdgeInsets.fromLTRB(32, 0, 29, 0),
                child: AuthSkip(onTap: _skip),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 29),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 9),
                    Text('KinSign AI', style: AuthStyles.brand),
                    const SizedBox(height: 58),
                    Text('Welcome Back!', style: AuthStyles.title),
                    const SizedBox(height: 10),
                    Text(
                      'Sign in to continue your sign language journey.',
                      style: AuthStyles.subtitle,
                    ),
                    const SizedBox(height: 49),
                    AuthField(
                      controller: _id,
                      hint: 'Email or Phone Number',
                      icon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.emailOrPhone,
                      autofillHints: const [AutofillHints.username],
                    ),
                    const SizedBox(height: 21),
                    AuthField(
                      controller: _password,
                      hint: 'Password',
                      icon: Icons.lock_outline_rounded,
                      obscure: true,
                      textInputAction: TextInputAction.done,
                      validator: (v) =>
                          Validators.required(v, field: 'Password'),
                      autofillHints: const [AutofillHints.password],
                    ),
                    const SizedBox(height: 19),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextLink(
                        label: 'Forgot Password?',
                        onTap: () => context.push(AppRoutes.forgotPassword),
                        style: AppText.inter(
                          14.1,
                          weight: FontWeight.w500,
                          color: AppColors.link,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),
                    AuthPrimaryButton(label: 'Sign In', onPressed: _signIn),
                  ],
                ),
              ),
              const Spacer(),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.only(left: 22),
                child: LinkText(
                  text: "Don't have an account? ",
                  link: 'Sign up',
                  onTap: () => context.push(AppRoutes.createAccount),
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
