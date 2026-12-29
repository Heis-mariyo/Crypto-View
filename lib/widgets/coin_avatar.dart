import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Crisp circular coin icon with Midnight Blue surface fallback.
class CoinAvatar extends StatelessWidget {
  final String symbol;
  final String imageUrl;
  final double size;

  const CoinAvatar({
    super.key,
    required this.symbol,
    required this.imageUrl,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    final label = symbol.isNotEmpty ? symbol[0].toUpperCase() : '?';

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surfaceElevated,
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: ClipOval(
        child: imageUrl.isEmpty
            ? _FallbackGlyph(label: label, size: size)
            : Image.network(
                imageUrl,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _FallbackGlyph(label: label, size: size),
              ),
      ),
    );
  }
}

class _FallbackGlyph extends StatelessWidget {
  final String label;
  final double size;

  const _FallbackGlyph({required this.label, required this.size});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        label,
        style: TextStyle(
          color: AppColors.accent,
          fontSize: size * 0.42,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
