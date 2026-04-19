import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PercentageInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;

    // Allow empty value
    if (text.isEmpty) return newValue;

    // Allow only digits & decimals
    final regex = RegExp(r'^\d{0,3}(\.\d{0,2})?$');
    if (!regex.hasMatch(text)) {
      return oldValue;
    }

    // Convert to number
    final value = double.tryParse(text);
    if (value == null) return oldValue;

    // Limit 0 to 100 including decimals
    if (value < 0 || value > 100) {
      return oldValue;
    }

    return newValue;
  }
}
