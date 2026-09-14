import 'package:flutter/material.dart';

/// The LagosKonect brand mark — the "LK" skyscraper/road icon (with the
/// wordmark baked into the same image at larger sizes), per the Figma design.
///
/// Was briefly replaced by a hand-drawn "LK" badge based on the *web* app's
/// favicon — that was wrong; the Figma (the actual design source for this
/// app) uses assets/images/logo.png throughout, so that's what this renders.
class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      height: size,
      errorBuilder: (_, __, ___) => Icon(
        Icons.account_balance,
        size: size,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
