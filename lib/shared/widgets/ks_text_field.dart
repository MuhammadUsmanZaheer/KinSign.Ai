import 'package:flutter/material.dart';

/// Text field used across the designs. The look differs per screen (border,
/// fill, radius, icon), so it is configured by each screen.
class KsTextField extends StatefulWidget {
  const KsTextField({
    super.key,
    this.controller,
    required this.hint,
    required this.textStyle,
    required this.hintStyle,
    required this.fillColor,
    this.height = 62,
    this.radius = 18,
    this.borderColor,
    this.borderWidth = 1.2,
    this.icon,
    this.iconColor,
    this.iconSize = 22,
    this.iconLeft = 20,
    this.textLeft = 56,
    this.obscure = false,
    this.showObscureToggle = true,
    this.hintAtTop = false,
    this.topPadding = 8,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.autofillHints,
    this.onChanged,
  });

  final TextEditingController? controller;
  final String hint;
  final TextStyle textStyle;
  final TextStyle hintStyle;
  final Color fillColor;
  final double height;
  final double radius;
  final Color? borderColor;
  final double borderWidth;
  final IconData? icon;
  final Color? iconColor;
  final double iconSize;

  /// Distance from the field's left edge to the icon.
  final double iconLeft;

  /// Distance from the field's left edge to the text.
  final double textLeft;

  /// Hides the text, with a show/hide eye button unless
  /// [showObscureToggle] is false.
  final bool obscure;
  final bool showObscureToggle;

  /// Some designs put the hint at the top of a taller field instead of
  /// centring it. [topPadding] sets its distance from the top.
  final bool hintAtTop;
  final double topPadding;

  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;

  @override
  State<KsTextField> createState() => _KsTextFieldState();
}

/// Natural line heights (ascent + descent) of the bundled fonts.
const Map<String?, double> _defaultLineHeight = {
  'Nunito': 1.364,
  'Inter': 1.21,
  'Outfit': 1.26,
};

class _KsTextFieldState extends State<KsTextField> {
  late bool _hidden = widget.obscure;

  OutlineInputBorder _border(Color? color, [double? width]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(widget.radius),
        borderSide: color == null
            ? BorderSide.none
            : BorderSide(color: color, width: width ?? widget.borderWidth),
      );

  @override
  Widget build(BuildContext context) {
    // The input row is as tall as the larger of the text line and the icon.
    final fontSize = widget.textStyle.fontSize ?? 16;
    final textLine =
        fontSize *
        (widget.textStyle.height ??
            _defaultLineHeight[widget.textStyle.fontFamily] ??
            1.25);
    final lineHeight = widget.icon == null
        ? textLine
        : (textLine > widget.iconSize ? textLine : widget.iconSize);
    final double top = widget.hintAtTop
        ? widget.topPadding
        : ((widget.height - lineHeight) / 2).clamp(0, double.infinity);
    final double bottom = (widget.height - lineHeight - top)
        .clamp(0, double.infinity)
        .toDouble();
    final left = widget.icon == null ? widget.iconLeft : widget.textLeft;

    Widget? suffix = widget.suffix;
    if (widget.obscure && widget.showObscureToggle) {
      suffix = IconButton(
        tooltip: _hidden ? 'Show password' : 'Hide password',
        onPressed: () => setState(() => _hidden = !_hidden),
        icon: Icon(
          _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          color: widget.iconColor,
          size: 26,
        ),
      );
    }

    final focusColor = widget.borderColor == null
        ? null
        : Color.lerp(widget.borderColor, Colors.black, 0.25);

    return TextFormField(
      controller: widget.controller,
      obscureText: _hidden,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      validator: widget.validator,
      autofillHints: widget.autofillHints,
      onChanged: widget.onChanged,
      style: widget.textStyle,
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: widget.fillColor,
        hintText: widget.hint,
        hintStyle: widget.hintStyle,
        contentPadding: EdgeInsets.fromLTRB(left, top, 12, bottom),
        prefixIcon: widget.icon == null
            ? null
            : Padding(
                padding: EdgeInsets.only(
                  left: widget.iconLeft,
                  right: widget.textLeft - widget.iconLeft - widget.iconSize,
                ),
                child: Icon(
                  widget.icon,
                  color: widget.iconColor,
                  size: widget.iconSize,
                ),
              ),
        prefixIconConstraints: const BoxConstraints(),
        suffixIcon: suffix == null
            ? null
            : Padding(padding: const EdgeInsets.only(right: 8), child: suffix),
        suffixIconConstraints: BoxConstraints(
          minWidth: 40,
          maxHeight: widget.height,
        ),
        border: _border(widget.borderColor),
        enabledBorder: _border(widget.borderColor),
        focusedBorder: _border(focusColor ?? Colors.black12, 1.6),
        errorBorder: _border(Theme.of(context).colorScheme.error),
        focusedErrorBorder: _border(Theme.of(context).colorScheme.error, 1.6),
      ),
    );
  }
}
