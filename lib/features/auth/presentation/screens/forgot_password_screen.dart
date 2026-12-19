import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/ks_button.dart';
import '../../../../shared/widgets/ks_screen.dart';
import '../../../../shared/widgets/ks_text_field.dart';
import '../../../../shared/widgets/link_text.dart';

/// 24 Forgot Password (NEW). Sends a reset link, then shows a confirmation
/// and a resend countdown.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const _resendSeconds = 45;

  final _formKey = GlobalKey<FormState>();
  final _id = TextEditingController();
  Timer? _timer;
  bool _sent = false;
  int _secondsLeft = 0;

  @override
  void dispose() {
    _timer?.cancel();
    _id.dispose();
    super.dispose();
  }

  void _send() {
    if (_secondsLeft > 0) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('You can resend the link in $_countdown')),
        );
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    // TODO(auth): send the reset link (Firebase Auth email / SMS).
    _timer?.cancel();
    setState(() {
      _sent = true;
      _secondsLeft = _resendSeconds;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) t.cancel();
      setState(() => _secondsLeft--);
    });
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.signIn);
    }
  }

  String get _countdown =>
      '${_secondsLeft ~/ 60}:${(_secondsLeft % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final link = AppText.outfit(
      15,
      weight: FontWeight.w700,
      color: AppColors.link,
      decoration: TextDecoration.underline,
    );
    final muted = AppText.outfit(15, color: AppColors.mutedOutfit);

    return KsScreen(
      padding: const EdgeInsets.symmetric(horizontal: 29),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _BackButton(onTap: _back),
            const SizedBox(height: 23),
            Text('KinSign AI', style: AppText.outfit(22.8)),
            const SizedBox(height: 44),
            Text(
              'Forgot Password?',
              style: AppText.outfit(
                36.3,
                weight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 13),
            Text(
              "Enter the email or phone number you signed up with. We'll "
              'send you a link to reset your password.',
              style: AppText.outfit(
                17,
                color: AppColors.mutedOutfit,
                height: 1.46,
              ),
            ),
            const SizedBox(height: 34),
            Text(
              'Email or Phone Number',
              style: AppText.outfit(14, weight: FontWeight.w600),
            ),
            const SizedBox(height: 13),
            KsTextField(
              controller: _id,
              hint: 'misbah@example.com',
              icon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              validator: Validators.emailOrPhone,
              height: 62,
              radius: 15,
              fillColor: AppColors.white,
              borderColor: AppColors.lineLight,
              borderWidth: 1,
              iconColor: const Color(0xFF6A625B),
              iconSize: 21,
              iconLeft: 18,
              textLeft: 52,
              textStyle: AppText.outfit(16, color: AppColors.ink),
              hintStyle: AppText.outfit(16, color: const Color(0xFF6B6560)),
            ),
            const SizedBox(height: 27),
            KsButton(
              label: 'Send Reset Link',
              onPressed: _send,
              color: AppColors.terracotta,
              height: 60,
              radius: 30,
              textStyle: AppText.outfit(
                17.5,
                weight: FontWeight.w700,
                color: const Color(0xFF3A1C10),
              ),
            ),
            if (_sent) ...[
              const SizedBox(height: 29),
              const _SentCard(),
              const SizedBox(height: 13),
              Center(
                child: _secondsLeft > 0
                    ? Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: "Didn't get it? ", style: muted),
                            TextSpan(
                              text: 'Resend in $_countdown',
                              style: link,
                            ),
                          ],
                        ),
                      )
                    : LinkText(
                        text: "Didn't get it? ",
                        link: 'Resend',
                        onTap: _send,
                        style: muted,
                        linkStyle: link,
                      ),
              ),
            ],
            const Spacer(),
            const SizedBox(height: 24),
            Center(
              child: LinkText(
                text: 'Remembered it? ',
                link: 'Sign in',
                onTap: _back,
                style: muted,
                linkStyle: link,
              ),
            ),
            const SizedBox(height: 0),
          ],
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Back',
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.lineLight),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: const SizedBox(
            width: 46,
            height: 46,
            child: Icon(
              Icons.arrow_back_rounded,
              size: 22,
              color: Color(0xFF1A1310),
            ),
          ),
        ),
      ),
    );
  }
}

class _SentCard extends StatelessWidget {
  const _SentCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(15, 16.5, 16, 16.5),
      decoration: BoxDecoration(
        color: AppColors.successBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: AppColors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Link sent!',
                  style: AppText.outfit(
                    16,
                    weight: FontWeight.w700,
                    color: const Color(0xFF141810),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Check your inbox or SMS. The link works for 30 minutes.',
                  style: AppText.outfit(
                    14,
                    color: const Color(0xFF495444),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
