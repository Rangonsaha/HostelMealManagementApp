import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// The Meal Khata mark: a khata (ledger) page with a margin rule, a bowl of rice and two entries.
///
/// Drawn on a 108×108 grid, the Android adaptive-icon canvas, so the launcher icon
/// (`android/app/src/main/res/drawable/ic_launcher_foreground.xml`) uses exactly these numbers.
/// The web and Windows icons are rendered from this class by `test/tool/app_icons_test.dart`.
abstract final class KhataGlyph {
  static const double grid = 108;

  /// Brand colours, fixed so the mark looks the same in light and dark themes.
  static const Color green = Color(0xFF146C5A);
  static const Color paper = Color(0xFFFFFFFF);

  /// The page, centred on the grid.
  static Path page() => Path()..addRRect(RRect.fromLTRBR(35, 32, 73, 76, const Radius.circular(4)));

  /// Everything printed on the page.
  static Path ink() => Path()
    ..addRect(const Rect.fromLTRB(42, 32, 44, 76)) // margin rule
    // Rice heaped above the bowl's rim.
    ..moveTo(52.5, 46)
    ..arcToPoint(const Offset(65.5, 46), radius: const Radius.circular(6.5))
    ..close()
    // The bowl.
    ..moveTo(49.5, 48)
    ..arcToPoint(const Offset(68.5, 48), radius: const Radius.circular(9.5), clockwise: false)
    ..close()
    // Two ledger entries.
    ..addRRect(RRect.fromLTRBR(48, 61.75, 70, 64.25, const Radius.circular(1.25)))
    ..addRRect(RRect.fromLTRBR(48, 67.75, 63, 70.25, const Radius.circular(1.25)));
}

/// The mark on a green tile.
///
/// [glyphScale] is the page's height as a share of the tile; [cornerRadius] is a share of
/// the tile's side (0 for a full-bleed square).
class KhataTilePainter extends CustomPainter {
  const KhataTilePainter({this.cornerRadius = 0.24, this.glyphScale = 0.62, this.inset = 0});

  final double cornerRadius;
  final double glyphScale;

  /// Empty space around the tile, as a share of the side (for icons that need a margin).
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide * (1 - inset * 2);
    final origin = Offset((size.width - side) / 2, (size.height - side) / 2);
    final tile = origin & Size.square(side);
    canvas.drawRRect(
      RRect.fromRectAndRadius(tile, Radius.circular(side * cornerRadius)),
      Paint()..color = KhataGlyph.green,
    );
    final scale = side * glyphScale / 44; // the page is 44 units tall
    canvas
      ..save()
      ..translate(tile.center.dx, tile.center.dy)
      ..scale(scale)
      ..translate(-KhataGlyph.grid / 2, -KhataGlyph.grid / 2)
      ..drawPath(KhataGlyph.page(), Paint()..color = KhataGlyph.paper)
      ..drawPath(KhataGlyph.ink(), Paint()..color = KhataGlyph.green)
      ..restore();
  }

  @override
  bool shouldRepaint(KhataTilePainter old) =>
      old.cornerRadius != cornerRadius || old.glyphScale != glyphScale || old.inset != inset;
}

/// The app's mark and name.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 36, this.showName = true});

  final double size;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      label: context.l10n.appName,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(size: Size.square(size), painter: const KhataTilePainter()),
          if (showName) ...[
            const SizedBox(width: Space.x3),
            Text(
              context.l10n.appName,
              style: AppType.heading.copyWith(color: p.textPrimary, fontSize: size * 0.5),
            ),
          ],
        ],
      ),
    );
  }
}

/// Heading block at the top of auth and onboarding screens.
class ScreenIntro extends StatelessWidget {
  const ScreenIntro({super.key, required this.title, this.message});

  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: AppType.title.copyWith(fontSize: 26, height: 32 / 26, color: p.textPrimary),
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: Space.x2),
          Text(message!, style: AppType.body.copyWith(color: p.textSecondary)),
        ],
      ],
    );
  }
}
