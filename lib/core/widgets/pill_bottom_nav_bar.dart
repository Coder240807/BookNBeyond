import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:travel_app/core/theme/app_colors.dart';
import 'package:travel_app/core/theme/app_dimension.dart';
import 'package:travel_app/core/theme/app_text.dart';
import 'package:travel_app/core/widgets/bottom_nav_destination.dart';

class PillBottomNavBar extends StatelessWidget {
  const PillBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    this.onTap,
  });

  final List<BottomNavBar> items;
  final int currentIndex;
  final ValueChanged<int>? onTap;

  (double width, double height) _iconSizeFor(BottomNavItem item) {
    return switch (item) {
      BottomNavItem.home => (
        AppDimens.navHomeIconWidth,
        AppDimens.navHomeIconHeight,
      ),
      BottomNavItem.community => (
        AppDimens.navPeopleIconWidth,
        AppDimens.navPeopleIconHeight,
      ),
      BottomNavItem.location => (
        AppDimens.navLocationIconWidth,
        AppDimens.navLocationIconHeight,
      ),
      BottomNavItem.document => (
        AppDimens.navDocumentIconWidth,
        AppDimens.navDocumentIconHeight,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimens.navBarWidth,
      height: AppDimens.navBarHeight,
      decoration: BoxDecoration(
        color: AppColors.navBarBackground,
        borderRadius: BorderRadius.circular(AppDimens.navBarRadius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.navBarShadow,
            offset: Offset(0, AppDimens.navBarShadowOffsetY),
            blurRadius: AppDimens.navBarShadowBlur,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimens.navBarRadius),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.navBarPaddingHorizontal,
            vertical: AppDimens.navBarPaddingVertical,
          ),
          child: LayoutBuilder(
            builder: ((context, constraints) {
              final double innerWidth = constraints.maxWidth;
              final double innerHeight = constraints.maxHeight;
              final double pillTop =
                  (innerHeight - AppDimens.navPillHeight) / 2;

              final double inactiveSlotWidth =
                  (innerWidth - AppDimens.navPillWidth) / (items.length - 1);

              double pillLeft = 0;
              for (var i = 0; i < currentIndex; i++) {
                pillLeft += inactiveSlotWidth;
              }

              return Stack(
                children: [
                  AnimatedPositioned(
                    left: pillLeft,
                    top: pillTop,
                    width: AppDimens.navPillWidth,
                    height: AppDimens.navPillHeight,
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.navPillBackground,
                        borderRadius: BorderRadius.circular(
                          AppDimens.navPillRadius,
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < items.length; i++) ...[
                        Builder(
                          builder: (context) {
                            final destination = items[i];
                            final isSelected = i == currentIndex;
                            final slotWidth = isSelected
                                ? AppDimens.navPillWidth
                                : inactiveSlotWidth;
                            final (iconWidth, iconHeight) = _iconSizeFor(
                              destination.item,
                            );
                            return Semantics(
                              button: true,
                              selected: isSelected,
                              label: destination.label,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => onTap?.call(i),
                                child: SizedBox(
                                  width: slotWidth,
                                  height: innerHeight,
                                  child: Center(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ExcludeSemantics(
                                          child: SvgPicture.asset(
                                            destination.svgAssetPath,
                                            width: iconWidth,
                                            height: iconHeight,
                                            colorFilter: ColorFilter.mode(
                                              isSelected
                                                  ? AppColors.navItemActive
                                                  : AppColors.navItemInactive,
                                              BlendMode.srcIn,
                                            ),
                                          ),
                                        ),
                                        AnimatedSize(
                                          duration: const Duration(
                                            milliseconds: 200,
                                          ),
                                          curve: Curves.easeOutCubic,
                                          child: isSelected
                                              ? Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        left: AppDimens
                                                            .navLabelSpacing,
                                                      ),
                                                  child: Text(
                                                    destination.label,
                                                    maxLines: 1,
                                                    softWrap: false,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    textAlign: TextAlign.center,
                                                    style: AppTextStyles
                                                        .navLabel
                                                        .copyWith(
                                                          color: AppColors
                                                              .navItemActive,
                                                        ),
                                                  ),
                                                )
                                              : const SizedBox.shrink(),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}
