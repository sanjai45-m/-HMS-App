import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/widgets/new_label_fields.dart';

import '../../../../../../../core/utils/helpers.dart';

class ProfileFieldRow extends StatelessWidget {
  final String icon;
  final String label;
  final String placeholder;
  final TextEditingController controller;
  final bool? isRequired;
  final int? length;
  final TextInputType? inputtype;

  const ProfileFieldRow({
    super.key,
    required this.icon,
    required this.label,
    required this.placeholder,
    required this.controller,
    this.isRequired,
    this.length,
    this.inputtype,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0,right: 8),
      child: buildLabelFieldWithIcon(
        label: label,
        hint: placeholder,
        controller: controller,
        iconPath: icon,
        isRequired: isRequired ?? false,
        length: length,
        keyboardType: inputtype ?? TextInputType.text,

      ),
    );
  }
}
