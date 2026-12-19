import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/ks_button.dart';
import '../../../../shared/widgets/ks_text_field.dart';
import '../../../../shared/widgets/link_text.dart';

/// Building blocks shared by 05 Sign In and 06 Create Account (Inter designs).
abstract final class AuthStyles {
  static TextStyle get skip =>
      AppText.inter(15.5, weight: FontWeight.w500, color: Colors.black);
  static TextStyle get brand =>
      AppText.inter(23.5, weight: FontWeight.w600, letterSpacing: -0.2);
  static TextStyle get title =>
      AppText.inter(32.7, weight: FontWeight.w600, letterSpacing: -0.6);
  static TextStyle get subtitle =>
      AppText.inter(16.1, color: AppColors.mutedInter, height: 1.62);
  static TextStyle get footer =>
      AppText.inter(14.1, color: AppColors.mutedInter);
  static TextStyle get link => AppText.inter(
    14.1,
    weight: FontWeight.w600,
    color: AppColors.link,
    decoration: TextDecoration.underline,
  );
}

class AuthSkip extends StatelessWidget {
  const AuthSkip({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) =>
      TextLink(label: 'skip', style: AuthStyles.skip, onTap: onTap);
}

class AuthField extends StatelessWidget {
  const AuthField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.validator,
    this.autofillHints,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final FormFieldValidator<String>? validator;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    return KsTextField(
      controller: controller,
      hint: hint,
      icon: icon,
      obscure: obscure,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      validator: validator,
      autofillHints: autofillHints,
      height: 62.5,
      radius: 19,
      fillColor: AppColors.fieldFill,
      borderColor: AppColors.fieldBorder,
      borderWidth: 1.2,
      iconColor: AppColors.mutedInter,
      iconSize: 23,
      iconLeft: 20,
      textLeft: 56,
      textStyle: AppText.inter(15, color: AppColors.brownInter),
      hintStyle: AppText.inter(
        15,
        color: AppColors.mutedInter,
        letterSpacing: 0.2,
      ),
    );
  }
}

class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return KsButton(
      label: label,
      onPressed: onPressed,
      color: AppColors.terracotta,
      height: 58.5,
      radius: 19,
      textStyle: AppText.inter(
        18.5,
        weight: FontWeight.w500,
        color: AppColors.brownDeep,
      ),
    );
  }
}
