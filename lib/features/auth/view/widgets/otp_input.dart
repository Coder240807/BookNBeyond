import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/core/theme/app_dimension.dart';
import 'package:travel_app/core/theme/app_text.dart';

class OtpInput extends StatefulWidget {
  const OtpInput({super.key, required this.onChanged, this.hasError = false});

  final ValueChanged<String> onChanged;
  final bool hasError;

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _focusNode.requestFocus,
      child: SizedBox(
        height: AppDimens.otpBoxSize,
        child: Stack(
          children: [
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _controller,
              builder: (_, value, __) => Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  AppDimens.otpLength,
                  (i) => _Box(
                    char: i < value.text.length ? value.text[i] : '',
                    hasError: widget.hasError,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(AppDimens.otpLength),
                  ],
                  showCursor: false,
                  onChanged: widget.onChanged,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.char, required this.hasError});

  final String char;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimens.otpBoxSize,
      height: AppDimens.otpBoxSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.otpBox,
        borderRadius: BorderRadius.circular(AppDimens.otpBoxRadius),
        border: Border.all(
          color: hasError ? AppColors.error : AppColors.otpBorder,
          width: AppDimens.otpBoxBorderWidth,
        ),
      ),
      child: Text(
        char,
        style: hasError ? AppTextStyles.inputError : AppTextStyles.input,
      ),
    );
  }
}
