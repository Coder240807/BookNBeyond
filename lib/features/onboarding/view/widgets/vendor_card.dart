import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum VendorCardType { transportation, toursAndTravel }

class VendorCardItem {
  const VendorCardItem({
    required this.type,
    required this.assetPath,
    required this.label,
  });

  final VendorCardType type;
  final String assetPath;
  final String label;
}

class VendorCardCarousel extends StatefulWidget {
  const VendorCardCarousel({
    super.key,
    this.items = defaultItems,
    this.initialIndex = 0,
    this.onChanged,
    this.onCardTap,
    this.height = 360,
  }) : assert(items.length >= 2, 'Provide at least 2 items for looping.');

  static const List<VendorCardItem> defaultItems = [
    VendorCardItem(
      type: VendorCardType.transportation,
      assetPath: 'assets/images/vendor/Transportation Card.png',
      label: 'Transportation',
    ),
    VendorCardItem(
      type: VendorCardType.toursAndTravel,
      assetPath: 'assets/images/vendor/Tours.png',
      label: 'Tours & Travel',
    ),
    VendorCardItem(
      type: VendorCardType.transportation,
      assetPath: 'assets/images/vendor/Transportation Card.png',
      label: 'Transportation',
    ),
  ];

  final List<VendorCardItem> items;
  final int initialIndex;
  final ValueChanged<VendorCardItem>? onChanged;
  final ValueChanged<VendorCardItem>? onCardTap;
  final double height;

  @override
  State<VendorCardCarousel> createState() => _VendorCardCarouselState();
}

class _VendorCardCarouselState extends State<VendorCardCarousel>
    with SingleTickerProviderStateMixin {
  static const double _centerAspect = 300 / 306;
  static const double _sideHeightRatio = 259 / 306;
  static const double _sideWidthRatio = 254 / 300;
  static const double _sideTopOffsetRatio = 24 / 306;

  static const double _centerRadius = 41;
  static const double _sideRadius = 28;

  late double _position;
  late int _lastNotifiedIndex;
  late final AnimationController _snapController;
  Animation<double>? _snapAnimation;
  final Map<String, Future<ByteData>> _assetFutures = {};

  @override
  void initState() {
    super.initState();
    _position = (widget.initialIndex % widget.items.length).toDouble();
    _lastNotifiedIndex = _normalize(_position.round());
    _snapController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 280),
        )..addListener(() {
          if (_snapAnimation != null) {
            setState(() => _position = _snapAnimation!.value);
            _notifyIfChanged();
          }
        });
  }

  @override
  void dispose() {
    _snapController.dispose();
    super.dispose();
  }

  int _normalize(int index) {
    final len = widget.items.length;
    return ((index % len) + len) % len;
  }

  double _shortestDelta(int itemIndex, double pos) {
    final len = widget.items.length.toDouble();
    double d = itemIndex - (pos % len);
    if (d > len / 2) d -= len;
    if (d < -len / 2) d += len;
    return d;
  }

  void _notifyIfChanged() {
    final current = _normalize(_position.round());
    if (current != _lastNotifiedIndex) {
      _lastNotifiedIndex = current;
      widget.onChanged?.call(widget.items[current]);
    }
  }

  void _animateTo(double target) {
    _snapController.stop();
    _snapAnimation = Tween<double>(begin: _position, end: target).animate(
      CurvedAnimation(parent: _snapController, curve: Curves.easeOutCubic),
    );
    _snapController.forward(from: 0);
  }

  Future<ByteData> _loadAsset(String path) =>
      _assetFutures.putIfAbsent(path, () => rootBundle.load(path));

  Widget _buildArtwork(VendorCardItem item) {
    return FutureBuilder<ByteData>(
      future: _loadAsset(item.assetPath),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('PNG load failed (${item.assetPath}): ${snapshot.error}');
          return _FallbackTile(label: item.label, detail: 'Missing PNG');
        }
        if (!snapshot.hasData) {
          return const ColoredBox(color: Color(0xFFF2F4F7));
        }

        final bytes = snapshot.data!.buffer.asUint8List();
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded || frame != null) return child;
            return const ColoredBox(color: Color(0xFFF2F4F7));
          },
          errorBuilder: (context, error, stackTrace) {
            debugPrint('PNG decode failed (${item.assetPath}): $error');
            return _FallbackTile(label: item.label, detail: 'Invalid PNG');
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final len = widget.items.length;

    final indices = List<int>.generate(len, (i) => i)
      ..sort((a, b) {
        final da = _shortestDelta(a, _position).abs();
        final db = _shortestDelta(b, _position).abs();
        return db.compareTo(da);
      });

    return SizedBox(
      height: widget.height,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: (_) => _snapController.stop(),
        onHorizontalDragUpdate: (details) {
          setState(() {
            _position -= details.primaryDelta! / 180.0;
          });
          _notifyIfChanged();
        },
        onHorizontalDragEnd: (details) {
          final velocity = details.primaryVelocity ?? 0;
          double target = _position.roundToDouble();
          if (velocity.abs() > 350) {
            target = velocity < 0
                ? _position.ceilToDouble()
                : _position.floorToDouble();
          }
          _animateTo(target);
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            final centerX = constraints.maxWidth / 2;

            // Stretch center card to full available height, keeping proportional width.
            final centerHeight = constraints.maxHeight;
            final centerWidth = centerHeight * _centerAspect;

            // Scale side cards in equal proportion to the center card.
            final sideHeight = centerHeight * _sideHeightRatio;
            final sideWidth = centerWidth * _sideWidthRatio;
            final sideTopOffset = centerHeight * _sideTopOffsetRatio;

            final radiusScale = centerHeight / 306;
            final centerRadius = _centerRadius * radiusScale;
            final sideRadius = _sideRadius * radiusScale;

            return Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                for (final i in indices) ...[
                  Builder(
                    builder: (context) {
                      final delta = _shortestDelta(
                        i,
                        _position,
                      ).clamp(-1.5, 1.5);
                      final t = (1.0 - delta.abs()).clamp(0.0, 1.0);

                      final width = _lerp(sideWidth, centerWidth, t);
                      final height = _lerp(sideHeight, centerHeight, t);
                      final radius = _lerp(sideRadius, centerRadius, t);
                      final topOffset = _lerp(sideTopOffset, 0, t);
                      final xOffset = delta * (centerWidth * 0.62);

                      final shadowColor = Color.lerp(
                        const Color(0x24000000),
                        const Color(0x33000000),
                        t,
                      )!;
                      final blurRadius = _lerp(54, 64, t);

                      final item = widget.items[i];

                      return Positioned(
                        left: centerX + xOffset - (width / 2),
                        top: topOffset,
                        child: GestureDetector(
                          onTap: () {
                            if (delta.abs() < 0.25) {
                              widget.onCardTap?.call(item);
                            } else {
                              _animateTo(_position + delta);
                            }
                          },
                          child: Container(
                            width: width,
                            height: height,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(radius),
                              boxShadow: [
                                BoxShadow(
                                  color: shadowColor,
                                  offset: const Offset(0, 4),
                                  blurRadius: blurRadius,
                                  spreadRadius: 0,
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(radius),
                              child: _buildArtwork(item),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  double _lerp(double a, double b, double t) => a + (b - a) * t;
}

class _FallbackTile extends StatelessWidget {
  const _FallbackTile({required this.label, required this.detail});

  final String label;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFEAECEF),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.broken_image_outlined, size: 32),
            const SizedBox(height: 6),
            Text(label, style: Theme.of(context).textTheme.titleSmall),
            Text(detail, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
