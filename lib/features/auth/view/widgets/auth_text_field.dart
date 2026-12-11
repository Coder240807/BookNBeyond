import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travel_app/core/theme/app_decoration.dart';
import 'package:travel_app/core/theme/app_dimension.dart';
import 'package:travel_app/core/theme/app_text.dart';

class AuthTextField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final int? maxLength;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool showError; // false: no message and no reserved line

  const AuthTextField({
    super.key,
    required this.label,
    required this.hint,
    this.controller,
    this.validator,
    this.onChanged,
    this.errorText,
    this.maxLength,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType,
    this.textInputAction,
    this.showError = true,
  });

  @override
  Widget build(BuildContext context) {
    const side = AppDimens.fieldPadding;
    const top = AppDimens.fieldVerticalPadding;

    return FormField<String>(
      initialValue: controller?.text ?? '',
      validator: (value) => validator?.call(controller?.text ?? value),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      builder: (field) {
        final error = errorText ?? field.errorText;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: AppDecorations.field(),
              child: Stack(
                children: [
                  // Fills the whole box, so tapping anywhere focuses it.
                  TextField(
                    controller: controller,
                    onChanged: (value) {
                      field.didChange(value);
                      onChanged?.call(value);
                    },
                    obscureText: obscureText,
                    keyboardType: keyboardType,
                    textInputAction: textInputAction,
                    maxLength: maxLength,
                    maxLengthEnforcement: MaxLengthEnforcement.enforced,
                    autocorrect: false,
                    style: error == null
                        ? AppTextStyles.input
                        : AppTextStyles.inputError,
                    decoration: InputDecoration(
                      hintText: hint,
                      counterText: '',
                      isCollapsed: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      // Top = 12 padding + 16 label + 4 gap
                      contentPadding: EdgeInsets.fromLTRB(
                        side,
                        top +
                            AppDimens.fieldLineHeight +
                            AppDimens.fieldLabelGap,
                        suffixIcon == null ? side : side + 32,
                        top,
                      ),
                    ),
                  ),
                  Positioned(
                    left: side,
                    top: top,
                    child: IgnorePointer(
                      child: Text(label, style: AppTextStyles.label),
                    ),
                  ),
                  if (suffixIcon != null)
                    Positioned(
                      right: side,
                      top: 0,
                      bottom: 0,
                      child: Center(child: suffixIcon),
                    ),
                ],
              ),
            ),
            // Reserved, so nothing moves when an error appears.
            if (showError)
              SizedBox(
                height: AppDimens.fieldGap,
                child: error == null
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(
                          top: AppDimens.errorGap,
                          left: side,
                          right: side,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(error, style: AppTextStyles.error),
                        ),
                      ),
              ),
          ],
        );
      },
    );
  }
}
