import 'package:flutter/material.dart';
import 'package:checkly/core/constants/strings.dart';

/// Long-press a title to see what it means and a picture of where to check.
class GuideTip extends StatelessWidget {
  const GuideTip({
    super.key,
    required this.title,
    required this.text,
    required this.image,
    required this.child,
  });

  final String title;
  final String? text; // null = no explanation for this title
  final String? image;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (text == null) return child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: () => _show(context),
      child: child,
    );
  }

  void _show(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final placeholder = Container(
      height: 180,
      width: double.infinity,
      color: cs.surfaceContainerHighest,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.photo_camera_outlined, size: 36, color: cs.outline),
          const SizedBox(height: 8),
          Text(Strings.photoSoon, style: TextStyle(color: cs.outline)),
        ],
      ),
    );

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title.replaceAll(RegExp(r'\s+'), ' ')),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text!),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    image ?? '',
                    width: double.infinity,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => placeholder,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(Strings.ok),
          ),
        ],
      ),
    );
  }
}
