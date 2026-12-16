import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/core/theme/app_decoration.dart';
import 'package:travel_app/core/theme/app_dimension.dart';
import 'package:travel_app/core/theme/app_text.dart';

class AuthTextField extends StatefulWidget {
  final String label;
  final String? hint; // no longer shown: the label is the only hint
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
  final bool isRequired; // adds a red asterisk to the label
  final double bottomGap; // reserved space below, used by the error message
  final Duration animationDuration;

  const AuthTextField({
    super.key,
    required this.label,
    this.hint,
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
    this.isRequired = false,
    this.bottomGap = AppDimens.fieldGap + AppDimens.errorGap,
    this.animationDuration = const Duration(milliseconds: 180),
  });

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  late final FocusNode _focusNode;
  TextEditingController? _internalController;
  bool _hasFocus = false;
  bool _hasText = false;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController!;

  /// The label stays centred until the field is used.
  bool get _isFloating => _hasFocus || _hasText;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode()..addListener(_handleFocusChange);
    if (widget.controller == null) {
      _internalController = TextEditingController();
    }
    _hasText = _effectiveController.text.isNotEmpty;
    _effectiveController.addListener(_handleTextChange);
  }

  @override
  void didUpdateWidget(covariant AuthTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _internalController)?.removeListener(
        _handleTextChange,
      );
      if (widget.controller == null && _internalController == null) {
        _internalController = TextEditingController(
          text: oldWidget.controller?.text ?? '',
        );
      } else if (widget.controller != null) {
        _internalController?.dispose();
        _internalController = null;
      }
      _hasText = _effectiveController.text.isNotEmpty;
      _effectiveController.addListener(_handleTextChange);
    }
  }

  void _handleFocusChange() {
    if (_hasFocus != _focusNode.hasFocus) {
      setState(() => _hasFocus = _focusNode.hasFocus);
    }
  }

  void _handleTextChange() {
    final nextHasText = _effectiveController.text.isNotEmpty;
    if (_hasText != nextHasText) {
      setState(() => _hasText = nextHasText);
    }
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_handleTextChange);
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    _internalController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const side = AppDimens.fieldPadding;
    const top = AppDimens.fieldVerticalPadding;
    // Typed text sits under the floating label.
    const inputTop = top + AppDimens.fieldLineHeight + AppDimens.fieldLabelGap;
    const floatingTop = top;
    // At rest the label is centred vertically in the field.
    const restingTop = (AppDimens.fieldHeight - AppDimens.fieldLineHeight) / 2;

    return FormField<String>(
      initialValue: _effectiveController.text,
      validator: (value) => widget.validator?.call(
        _effectiveController.text.isNotEmpty
            ? _effectiveController.text
            : value,
      ),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      builder: (field) {
        final error = widget.errorText ?? field.errorText;
        final isFloating = _isFloating;
        final errorPadding = (widget.bottomGap - AppDimens.fieldLineHeight) / 2;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: AppDecorations.field(),
              child: Stack(
                children: [
                  TextField(
                    controller: _effectiveController,
                    focusNode: _focusNode,
                    onChanged: (value) {
                      field.didChange(value);
                      widget.onChanged?.call(value);
                    },
                    obscureText: widget.obscureText,
                    keyboardType: widget.keyboardType,
                    textInputAction: widget.textInputAction,
                    maxLength: widget.maxLength,
                    maxLengthEnforcement: MaxLengthEnforcement.enforced,
                    autocorrect: false,
                    style: error == null
                        ? AppTextStyles.fieldText
                        : AppTextStyles.fieldTextError,
                    decoration: InputDecoration(
                      counterText: '',
                      isCollapsed: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.fromLTRB(
                        side,
                        inputTop,
                        widget.suffixIcon == null ? side : side + 32,
                        top,
                      ),
                    ),
                  ),
                  // Label slides from the centre of the field up to the top.
                  AnimatedPositioned(
                    duration: widget.animationDuration,
                    curve: Curves.easeOutCubic,
                    left: side,
                    top: isFloating ? floatingTop : restingTop,
                    child: IgnorePointer(
                      child: AnimatedDefaultTextStyle(
                        duration: widget.animationDuration,
                        curve: Curves.easeOutCubic,
                        style: isFloating
                            ? AppTextStyles.label
                            : AppTextStyles.fieldText.copyWith(
                                color: AppTextStyles.label.color,
                              ),
                        child: Text.rich(
                          TextSpan(
                            text: widget.label,
                            children: [
                              if (widget.isRequired)
                                const TextSpan(
                                  text: '*',
                                  style: TextStyle(
                                    color: AppColors.requiredStar,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (widget.suffixIcon != null)
                    Positioned(
                      right: side,
                      top: 0,
                      bottom: 0,
                      child: Center(child: widget.suffixIcon),
                    ),
                ],
              ),
            ),

            if (widget.showError)
              SizedBox(
                height: widget.bottomGap,
                child: error == null
                    ? null
                    : Padding(
                        padding: EdgeInsets.fromLTRB(
                          side,
                          errorPadding,
                          side,
                          errorPadding,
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
