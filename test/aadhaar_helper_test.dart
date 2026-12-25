import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pbg_app/Utils/common_widgets/res/enums.dart';
import 'package:pbg_app/Utils/common_widgets/res/environment_config.dart';
import 'package:pbg_app/Utils/common_widgets/text_form_widget.dart';
import 'package:pbg_app/features/RegistrationForm/helper/aadhaar_helper.dart';

void main() {
  test('recognises the spellings of Aadhaar', () {
    for (final name in ["Aadhaar", "Aadhar Card", "ADHAR CARD", "Adhaar"]) {
      expect(AadhaarHelper.isAadhaar(name), isTrue, reason: name);
    }
  });

  test('other documents are not Aadhaar', () {
    for (final name in [
      null,
      "",
      "PAN Card",
      "Voter ID",
      "Passport",
      "Driving Licence",
      "Ration Card",
    ]) {
      expect(AadhaarHelper.isAadhaar(name), isFalse, reason: "$name");
    }
  });

  test('mask hides the first eight characters', () {
    expect(AadhaarHelper.mask(""), "");
    expect(AadhaarHelper.mask("12345"), "*****");
    expect(AadhaarHelper.mask("123456789"), "********9");
    expect(AadhaarHelper.mask("123456789012"), "********9012");
  });

  test('isValid accepts exactly twelve digits', () {
    expect(AadhaarHelper.isValid("123456789012"), isTrue);
    for (final value in ["", "9012", "12345678901", "1234567890123", "12345678901A"]) {
      expect(AadhaarHelper.isValid(value), isFalse, reason: value);
    }
  });

  testWidgets('field draws the mask but keeps the actual number',
      (tester) async {
    bool isAadhaar = true;
    final controller = AadhaarTextController(isAadhaar: () => isAadhaar);
    addTearDown(controller.dispose);

    late StateSetter rebuild;
    String drawn() => tester
        .state<EditableTextState>(find.byType(EditableText))
        .renderEditable
        .text!
        .toPlainText();

    // TextFieldWidget reads its colours from EnvironmentConfig, which sits at
    // the root of the app and is never rebuilt.
    await tester.pumpWidget(EnvironmentConfig(
      flavors: EnvironmentFlavors.prodAGCL,
      child: MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(builder: (context, setState) {
            rebuild = setState;
            return TextFieldWidget(
              labelText: "Number",
              controller: controller,
              enableInteractiveSelection: !isAadhaar,
            );
          }),
        ),
      ),
    ));
    await tester.enterText(find.byType(EditableText), "123456789012");
    await tester.pump();

    expect(drawn(), "********9012");
    expect(controller.text, "123456789012");

    rebuild(() => isAadhaar = false);
    await tester.pump();

    expect(drawn(), "123456789012");
  });
}
