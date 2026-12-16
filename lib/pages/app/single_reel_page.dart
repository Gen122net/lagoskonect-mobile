import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lagoskonnect/models/reel.dart';
import 'package:lagoskonnect/widgets/reel_widget.dart';

/// One reel, full screen — opened from a member's profile.
class SingleReelPage extends StatelessWidget {
  final Reel reel;
  const SingleReelPage({super.key, required this.reel});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            ReelWidget(reel: reel),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Material(
                  color: Colors.black.withValues(alpha: 0.3),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).maybePop(),
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
