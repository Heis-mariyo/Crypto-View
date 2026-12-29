import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FloatingNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const FloatingNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

/// Compact, centered floating bottom navigation with a single continuous
/// sliding active pill and icon-on-active-only reveal.
class FloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final List<FloatingNavItem> items;
  final ValueChanged<int> onTap;

  const FloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.items,
    required this.onTap,
  });

  static const Duration _animDuration = Duration(milliseconds: 320);
  static const Curve _animCurve = Cubic(0.22, 1.0, 0.36, 1.0);
  static const double _outerPadding = 5.0;
  static const double _trackHeight = 38.0;
  static const double _activeWeight = 1.36;
  static const double _inactiveWeight = 0.82;

  double _resolveDockWidth(double screenWidth) {
    if (screenWidth >= 1024) return 320.0;
    if (screenWidth >= 600) return (screenWidth * 0.42).clamp(280.0, 320.0);
    return (screenWidth * 0.66).clamp(240.0, 300.0);
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final screenWidth = MediaQuery.sizeOf(context).width;
    final dockWidth = _resolveDockWidth(screenWidth);
    final innerWidth = dockWidth - (_outerPadding * 2);

    final totalWeight =
        _activeWeight + (items.length - 1).clamp(0, items.length) * _inactiveWeight;
    final unit = innerWidth / totalWeight;

    double slotWidth(int index) =>
        unit * (index == currentIndex ? _activeWeight : _inactiveWeight);

    var pillLeft = 0.0;
    for (var i = 0; i < currentIndex && i < items.length; i++) {
      pillLeft += slotWidth(i);
    }
    final pillWidth = slotWidth(currentIndex.clamp(0, items.length - 1));

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Center(
          heightFactor: 1.0,
          child: SizedBox(
            width: dockWidth,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: Container(
                  padding: const EdgeInsets.all(_outerPadding),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: AppColors.borderStrong,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.45),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: SizedBox(
                    height: _trackHeight,
                    child: Stack(
                      children: [
                        AnimatedPositioned(
                          duration: _animDuration,
                          curve: _animCurve,
                          left: pillLeft,
                          top: 0,
                          bottom: 0,
                          width: pillWidth,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.accentSoft,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: AppColors.borderAccent,
                                width: 1,
                              ),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            for (var i = 0; i < items.length; i++)
                              _NavSlotItem(
                                item: items[i],
                                width: slotWidth(i),
                                isSelected: i == currentIndex,
                                duration: _animDuration,
                                curve: _animCurve,
                                onTap: () => onTap(i),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavSlotItem extends StatelessWidget {
  final FloatingNavItem item;
  final double width;
  final bool isSelected;
  final Duration duration;
  final Curve curve;
  final VoidCallback onTap;

  const _NavSlotItem({
    required this.item,
    required this.width,
    required this.isSelected,
    required this.duration,
    required this.curve,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: duration,
        curve: curve,
        width: width,
        height: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRect(
              child: AnimatedAlign(
                duration: duration,
                curve: curve,
                alignment: Alignment.centerLeft,
                widthFactor: isSelected ? 1.0 : 0.0,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  opacity: isSelected ? 1.0 : 0.0,
                  child: AnimatedScale(
                    duration: duration,
                    curve: curve,
                    scale: isSelected ? 1.0 : 0.55,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 5),
                      child: Icon(
                        item.activeIcon,
                        size: 17,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Flexible(
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
