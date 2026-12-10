import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';

/// Uygulama logosu: lacivert zemin üzerinde /ə/ ve altında açık bir sözlük.
/// Ortada krem şva (ə), iki yanında bordo eğik çizgi: sözlüklerde okunuş /…/ arasında yazılır;
/// ə İngilizcenin en sık sesidir ve Türkçede yoktur. Kitap, uygulamanın bir sözlük olduğunu söyler.
/// Uygulama simgesiyle aynı çizim ve oranlar (`tool/make_icons.ps1`, 512 birimlik kare).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    // Align: üst widget genişliği zorlasa da (ör. AlertDialog simge yuvası) logo kare kalır.
    child: Align(
      widthFactor: 1,
      heightFactor: 1,
      child: SizedBox.square(dimension: size, child: CustomPaint(painter: _LogoPainter())),
    ),
  );
}

class _LogoPainter extends CustomPainter {
  static const _rose = Color(0xFFC2505C);
  static const _page = Color(0xFFE4D3B0); // sağ sayfa: biraz gölgeli krem

  // 512 birimlik tasarım karesindeki ölçüler.
  static const _slashH = 140.0, _slashW = 22.0, _slashY = 184.0;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(s * 0.234)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2A4C78), Color(0xFF16304F)],
        ).createShader(Offset.zero & size),
    );

    canvas.save();
    canvas.scale(s / 512);

    final rose = Paint()..color = _rose;
    for (final cx in [156.0, 356.0]) {
      const slant = _slashH * 0.32;
      canvas.drawPath(
        Path()
          ..moveTo(cx - slant / 2 - _slashW / 2, _slashY + _slashH / 2)
          ..lineTo(cx + slant / 2 - _slashW / 2, _slashY - _slashH / 2)
          ..lineTo(cx + slant / 2 + _slashW / 2, _slashY - _slashH / 2)
          ..lineTo(cx - slant / 2 + _slashW / 2, _slashY + _slashH / 2)
          ..close(),
        rose,
      );
    }

    // ə küçük harftir; görünen yüksekliği yaklaşık x-yüksekliği (yazı boyutunun ~%52'si).
    const fontSize = _slashH * 0.84 / 0.52;
    final schwa = TextPainter(
      text: const TextSpan(
        text: 'ə',
        style: TextStyle(
          fontFamily: AppTheme.serif,
          fontWeight: FontWeight.w700,
          fontSize: fontSize,
          height: 1,
          color: AppTheme.cream,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    // Metin kutusu x-yüksekliğinin üstünde boşluk bırakır; glifin ortası kutunun ~%57'sindedir.
    schwa.paint(canvas, Offset(256 - schwa.width / 2, _slashY - schwa.height * 0.57));

    canvas.drawPath(_pageAt(-1), Paint()..color = AppTheme.cream);
    canvas.drawPath(_pageAt(1), Paint()..color = _page);
    canvas.restore();
  }

  /// Açık kitabın bir sayfası; [dir] -1 sol, 1 sağ. Ortada sırt boşluğu kalır.
  static Path _pageAt(double dir) {
    double x(double v) => 256 + dir * v;
    return Path()
      ..moveTo(x(3), 398)
      ..cubicTo(x(50), 370, x(110), 364, x(168), 376)
      ..lineTo(x(168), 320)
      ..cubicTo(x(110), 308, x(50), 314, x(3), 342)
      ..close();
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => false;
}
