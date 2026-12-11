/// Values are for the 393 x 852 Figma frame in logical pixels.
/// Content: 142 header + 40 + 328 form + 40 + 22 footer = 572.
abstract final class AppDimens {
  static const pagePadding = 24.0;
  static const minVerticalPadding = 24.0;
  static const sectionGap = 40.0;

  // Header = 66 logo + 24 + 52 text block (29 + 4 + 19) = 142
  static const logoSize = 66.0;
  static const logoGap = 24.0;
  static const titleGap = 4.0;

  // Form = 60 + 20 + 60 + 20 + 20 + 20 + 54 + 20 + 54 = 328
  static const fieldHeight = 60.0;
  static const fieldGap = 20.0;
  static const rowHeight = 20.0;
  static const buttonHeight = 54.0;
  static const buttonRadius = 55.0;
  static const buttonIconGap = 10.0;
  static const googleIconSize = 20.0;
  static const eyeIconSize = 20.0;

  static const footerHeight = 22.0;

  static const fieldPadding = 14.0; // left and right
  static const fieldVerticalPadding = 12.0;
  static const fieldLineHeight = 16.0;
  static const fieldLabelGap = 4.0;
  static const fieldRadius = 14.0;
  static const checkboxSize = 16.0;
  static const errorGap = 4.0;
  static const errorBorderWidth = 1.0;
}
