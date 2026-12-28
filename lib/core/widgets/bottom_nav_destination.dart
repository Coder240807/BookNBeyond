enum BottomNavItem {
  home,
  community,
  location,
  document;

  String get label => switch (this) {
    BottomNavItem.home => 'Home',
    BottomNavItem.community => 'Community',
    BottomNavItem.location => 'Location',
    BottomNavItem.document => 'Document',
  };
}

class BottomNavBar {
  const BottomNavBar({required this.item, required this.svgAssetPath});

  final BottomNavItem item;
  final String svgAssetPath;

  String get label => item.label;
}
