import 'package:flutter/material.dart';

/// "Plain text + tappable link" line, e.g. "Don't have an account? Sign up".
class LinkText extends StatelessWidget {
  const LinkText({
    super.key,
    required this.text,
    required this.link,
    required this.onTap,
    required this.style,
    required this.linkStyle,
  });

  final String text;
  final String link;
  final VoidCallback onTap;
  final TextStyle style;
  final TextStyle linkStyle;

  @override
  Widget build(BuildContext context) {
    // Wrap (not Row) so large system font sizes flow onto a second line.
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(text, style: style),
        TextLink(label: link, style: linkStyle, onTap: onTap),
      ],
    );
  }
}

/// Small tappable text with a comfortable tap target.
class TextLink extends StatelessWidget {
  const TextLink({
    super.key,
    required this.label,
    required this.style,
    required this.onTap,
  });

  final String label;
  final TextStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Text(label, style: style),
      ),
    );
  }
}
