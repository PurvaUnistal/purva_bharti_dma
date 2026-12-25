import 'package:flutter/material.dart';

/// Aadhaar numbers are entered and sent in full, but only the last four of the
/// twelve digits are shown.
class AadhaarHelper {
  /// Matches "Aadhaar", "Aadhar", "Adhar" and "Adhaar".
  static final RegExp _aadhaarName =
      RegExp(r'a{1,2}dha{1,2}r', caseSensitive: false);

  static bool isAadhaar(String? documentName) =>
      _aadhaarName.hasMatch(documentName ?? '');

  static bool isValid(String number) => RegExp(r'^[0-9]{12}$').hasMatch(number);

  /// [number] with its first eight characters shown as *.
  static String mask(String number) {
    final int hidden = number.length < 8 ? number.length : 8;
    return '*' * hidden + number.substring(hidden);
  }
}

/// Keeps the actual number in [text] and only draws it masked while
/// [isAadhaar] returns true.
class AadhaarTextController extends TextEditingController {
  final bool Function() isAadhaar;

  AadhaarTextController({required this.isAadhaar});

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    if (!isAadhaar()) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    return TextSpan(style: style, text: AadhaarHelper.mask(text));
  }
}
