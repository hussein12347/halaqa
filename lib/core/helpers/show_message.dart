import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

class ShowMessage {
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static ToastificationItem showToast(
    String message, {
    String? description,
    Color backgroundColor = const Color(0xFFDC2626),
    ToastificationType? type,
    Duration autoCloseDuration = const Duration(seconds: 3),
    AlignmentGeometry alignment = Alignment.bottomCenter,
    BuildContext? context,
  }) {
    final resolvedType =
        type ??
        (backgroundColor == Colors.green
            ? ToastificationType.success
            : ToastificationType.error);

    final (accentColor, iconData) = switch (resolvedType) {
      ToastificationType.success => (
        const Color(0xFF16A34A),
        Icons.check_circle_outline_rounded,
      ),
      ToastificationType.info => (
        const Color(0xFF0284C7),
        Icons.info_outline_rounded,
      ),
      ToastificationType.warning => (
        const Color(0xFFD97706),
        Icons.warning_amber_rounded,
      ),
      _ => (const Color(0xFFDC2626), Icons.error_outline_rounded),
    };

    return toastification.showCustom(
      context: context,
      alignment: alignment,
      autoCloseDuration: autoCloseDuration,
      animationDuration: const Duration(milliseconds: 240),
      builder: (ctx, holder) {
        return Center(
          child: Dismissible(
            key: ValueKey(holder.id),
            direction: DismissDirection.horizontal,
            onDismissed: (_) =>
                toastification.dismiss(holder, showRemoveAnimation: false),
            child: GestureDetector(
              onTap: () => toastification.dismiss(holder),
              onVerticalDragEnd: (details) {
                if ((details.primaryVelocity ?? 0) > 80) {
                  toastification.dismiss(holder);
                }
              },
              child: Container(
                margin:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.25),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(iconData, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            message,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              decoration: TextDecoration.none,
                            ),
                          ),
                          if (description != null)
                            Text(
                              description,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Colors.white70,
                                decoration: TextDecoration.none,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static ToastificationItem info(
    String message, {
    String? description,
    BuildContext? context,
    Duration autoCloseDuration = const Duration(seconds: 3),
    AlignmentGeometry alignment = Alignment.bottomCenter,
  }) {
    return showToast(
      message,
      description: description,
      context: context,
      type: ToastificationType.info,
      backgroundColor: const Color(0xFF0284C7),
      autoCloseDuration: autoCloseDuration,
      alignment: alignment,
    );
  }

  static ToastificationItem success(
    String message, {
    String? description,
    BuildContext? context,
    Duration autoCloseDuration = const Duration(seconds: 3),
    AlignmentGeometry alignment = Alignment.bottomCenter,
  }) {
    return showToast(
      message,
      description: description,
      context: context,
      type: ToastificationType.success,
      backgroundColor: const Color(0xFF16A34A),
      autoCloseDuration: autoCloseDuration,
      alignment: alignment,
    );
  }

  static ToastificationItem error(
    String message, {
    String? description,
    BuildContext? context,
    Duration autoCloseDuration = const Duration(seconds: 3),
    AlignmentGeometry alignment = Alignment.bottomCenter,
  }) {
    return showToast(
      message,
      description: description,
      context: context,
      type: ToastificationType.error,
      backgroundColor: const Color(0xFFDC2626),
      autoCloseDuration: autoCloseDuration,
      alignment: alignment,
    );
  }
}
