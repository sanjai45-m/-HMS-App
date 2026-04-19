import 'package:flutter/services.dart';

class Aadharinputformatter extends TextInputFormatter{
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    String value = newValue.text.replaceAll(' ', '');
    if (value.length > 12) value = value.substring(0, 12);

    String formatted = '';
    for (int i = 0; i < value.length; i++) {
      formatted += value[i];
      if ((i + 1) % 4 == 0 && i + 1 != value.length) {
        formatted += ' ';
      }
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}