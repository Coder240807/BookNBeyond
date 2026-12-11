import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/core/theme/app_dimension.dart';
import 'package:travel_app/core/theme/app_text.dart';

class OtpFields extends StatefulWidget {
  const OtpFields({super.key, required this.onChanged, this.hasError = false});

  final ValueChanged<String> onChanged;
  final bool hasError;

  @override
  State<OtpFields> createState() => _OtpFieldsState();
}

class _OtpFieldsState extends State<OtpFields> {
  static const _len = AppDimens.otpLength;

  final _controllers = List.generate(_len, (_) => TextEditingController());
  final _nodes = List.generate(_len, (_) => FocusNode());

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < _len; i++) {
      _nodes[i].addListener(() {
        if (_nodes[i].hasFocus) _selectAll(i);
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  // Selecting the content makes a new digit replace the old one.
  void _selectAll(int i) => _controllers[i].selection = TextSelection(
    baseOffset: 0,
    extentOffset: _controllers[i].text.length,
  );

  void _notify() => widget.onChanged(_controllers.map((c) => c.text).join());

  void _onChanged(int i, String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');

    if (digits.isEmpty) {
      _controllers[i].clear();
      _notify();
      return;
    }

    if (digits.length == 1) {
      _controllers[i].text = digits;
      _notify();
      if (i < _len - 1) _nodes[i + 1].requestFocus();
      return;
    }

    // Paste or autofill: spread the digits across the boxes.
    var index = digits.length >= _len ? 0 : i;
    for (final ch in digits.split('')) {
      if (index >= _len) break;
      _controllers[index].text = ch;
      index++;
    }
    _notify();
    _nodes[min(index, _len - 1)].requestFocus();
  }

  KeyEventResult _onKey(int i, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[i].text.isEmpty &&
        i > 0) {
      _controllers[i - 1].clear();
      _nodes[i - 1].requestFocus();
      _notify();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppDimens.otpBoxRadius),
    borderSide: BorderSide(color: color, width: AppDimens.otpBoxBorderWidth),
  );

  @override
  Widget build(BuildContext context) {
    final idle = widget.hasError ? AppColors.error : AppColors.otpBorder;
    final focused = widget.hasError ? AppColors.error : AppColors.primary;

    return AutofillGroup(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(_len, (i) {
          return SizedBox(
            width: AppDimens.otpBoxSize,
            height: AppDimens.otpBoxSize,
            child: Focus(
              onKeyEvent: (_, event) => _onKey(i, event),
              child: TextField(
                controller: _controllers[i],
                focusNode: _nodes[i],
                autofocus: i == 0,
                autofillHints: i == 0
                    ? const [AutofillHints.oneTimeCode]
                    : null,
                keyboardType: TextInputType.number,
                expands: true, // fills the 50 x 50 SizedBox
                maxLines: null, // required when expands is true
                textAlign: TextAlign.center,
                textAlignVertical: TextAlignVertical.center,
                cursorColor: AppColors.primary,
                style: widget.hasError
                    ? AppTextStyles.inputError
                    : AppTextStyles.input,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onTap: () => _selectAll(i),
                onChanged: (v) => _onChanged(i, v),
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: AppColors.otpBox,
                  contentPadding: EdgeInsets.zero,
                  border: _border(idle),
                  enabledBorder: _border(idle),
                  focusedBorder: _border(focused),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
