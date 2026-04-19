import 'package:flutter/material.dart';
import '../../utils/constant.dart';
import 'animated_toast.dart';

class ToastService {
  static OverlayEntry? _currentToast;

  static void show({
    required BuildContext context,
    required String message,
    required String imagePath,
    Color backgroundColor = Colors.green,
    Duration duration = const Duration(seconds: 3),
    ToastPosition position = ToastPosition.top,
    bool dismissible = true,
  }) {
    _dismissCurrentToast();

    final overlay = Overlay.of(context);
    _currentToast = OverlayEntry(
      builder: (context) => Positioned(
        top: position == ToastPosition.top
            ? MediaQuery.of(context).padding.top + 20
            : null,
        bottom: position == ToastPosition.bottom
            ? MediaQuery.of(context).padding.bottom + 20
            : null,
        left: 20,
        right: 20,
        child: GestureDetector(
          onTap: dismissible ? () => _dismissCurrentToast() : null,
          child: AnimatedToast(
            message: message,
            imagePath: imagePath,
            backgroundColor: backgroundColor,
          ),
        ),
      ),
    );

    overlay.insert(_currentToast!);

    Future.delayed(duration, _dismissCurrentToast);
  }

  static void _dismissCurrentToast() {
    _currentToast?.remove();
    _currentToast = null;
  }

  static void showSuccess(BuildContext context, String message) {
    show(
      context: context,
      message: message,
      imagePath: ImagePath.success,
      backgroundColor: Colors.black,
      position: ToastPosition.bottom,
    );
  }

  static void showError(BuildContext context, String message) {
    show(
      context: context,
      message: message,
      imagePath: ImagePath.error,
      backgroundColor: Colors.black,
      position: ToastPosition.bottom,
    );
  }
}

enum ToastPosition { top, bottom }
