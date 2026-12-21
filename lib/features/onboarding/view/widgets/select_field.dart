import 'package:flutter/material.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/core/theme/app_decoration.dart';
import 'package:travel_app/core/theme/app_dimension.dart';
import 'package:travel_app/core/theme/app_text.dart';

class SelectField extends StatelessWidget {
  const SelectField({
    super.key,
    required this.label,
    required this.options,
    required this.onChanged,
    this.value,
    this.isRequired = false,
    this.bottomGap = AppDimens.setupFieldGap,
  });

  final String label;
  final List<String> options;
  final String? value;
  final ValueChanged<String> onChanged;
  final bool isRequired;
  final double bottomGap;

  Future<void> _pick(BuildContext context) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.background,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in options)
              ListTile(
                title: Text(option, style: AppTextStyles.fieldText),
                onTap: () => Navigator.pop(sheet, option),
              ),
          ],
        ),
      ),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    const side = AppDimens.fieldPadding;
    const top = AppDimens.fieldVerticalPadding;
    const inputTop = top + AppDimens.fieldLineHeight + AppDimens.fieldLabelGap;
    const restingTop = (AppDimens.fieldHeight - AppDimens.fieldLineHeight) / 2;
    const duration = Duration(milliseconds: 180);
    final hasValue = value != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _pick(context),
          child: Container(
            height: AppDimens.fieldHeight,
            decoration: AppDecorations.field(),
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  left: side,
                  top: hasValue ? top : restingTop,
                  child: AnimatedDefaultTextStyle(
                    duration: duration,
                    curve: Curves.easeOutCubic,
                    style: hasValue
                        ? AppTextStyles.label
                        : AppTextStyles.fieldText.copyWith(
                            color: AppTextStyles.label.color,
                          ),
                    child: Text.rich(
                      TextSpan(
                        text: label,
                        children: [
                          if (isRequired)
                            const TextSpan(
                              text: '*',
                              style: TextStyle(color: AppColors.requiredStar),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (hasValue)
                  Positioned(
                    left: side,
                    top: inputTop,
                    child: Text(value!, style: AppTextStyles.fieldText),
                  ),
                const Positioned(
                  right: side,
                  top: 0,
                  bottom: 0,
                  child: Center(child: _Chevron()),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: bottomGap),
      ],
    );
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    decoration: const BoxDecoration(
      color: AppColors.primary,
      shape: BoxShape.circle,
    ),
    child: const Icon(
      Icons.keyboard_arrow_down,
      size: 16,
      color: AppColors.onPrimary,
    ),
  );
}
