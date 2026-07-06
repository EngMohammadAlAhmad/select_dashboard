import 'dart:ui';
import 'package:flutter/material.dart';

class CategoryToggleLoadingOverlay extends StatelessWidget {
  const CategoryToggleLoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 3.0, sigmaY: 3.0),
        child: Container(
          color: Colors.black.withValues(alpha: 0.15),
          child: const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}