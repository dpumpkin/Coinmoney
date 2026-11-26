import 'package:flutter/material.dart';

/// 3D-styled circular cryptocurrency badge matching the Figma coin icons.
class CoinBadge extends StatelessWidget {
  const CoinBadge({
    super.key,
    required this.symbol,
    this.size = 40,
  });

  final String symbol;
  final double size;

  @override
  Widget build(BuildContext context) {
    final upper = symbol.toUpperCase();

    // Use SVG assets for BTC, ETH, SOL
    if (upper == 'BTC' || upper == 'ETH' || upper == 'SOL') {
      return _buildSvgBadge(upper);
    }

    // Fallback to gradient badge for other coins
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: _gradientFor(upper),
        boxShadow: [
          BoxShadow(
            color: _primaryColorFor(upper).withValues(alpha: 0.28),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: size * 0.82,
          height: size * 0.82,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.30),
              width: 1.5,
            ),
          ),
          child: Center(child: _glyphFor(upper, size)),
        ),
      ),
    );
  }

  Widget _buildSvgBadge(String symbol) {
    final assetName = switch (symbol) {
      'BTC' => 'assets/Bitcoin (1).png',
      'ETH' => 'assets/Ethereum.png',
      'SOL' => 'assets/Solana (1).png',
      _ => 'assets/Bitcoin (1).png',
    };

    return Image.asset(
      assetName,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }

  Color _primaryColorFor(String s) {
    switch (s) {
      case 'BTC':
        return const Color(0xFFF7931A);
      case 'ETH':
        return const Color(0xFF627EEA);
      case 'SOL':
        return const Color(0xFF28C3A9);
      case 'ATOM':
        return const Color(0xFF565E72);
      case 'CRO':
        return const Color(0xFF3E4C73);
      case 'ADA':
        return const Color(0xFF3468D1);
      case 'USDT':
        return const Color(0xFF26A17B);
      case 'BNB':
        return const Color(0xFFF3BA2F);
      case 'LTC':
        return const Color(0xFF345D9D);
      case 'LINK':
        return const Color(0xFF2A5ADA);
      case 'FARM':
        return const Color(0xFF00A86B);
      default:
        return const Color(0xFF2F66F6);
    }
  }

  Gradient _gradientFor(String s) {
    if (s == 'SOL') {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF9945FF), Color(0xFF14F195)],
      );
    }
    final base = _primaryColorFor(s);
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.lerp(base, Colors.white, 0.25) ?? base,
        base,
      ],
    );
  }

  Widget _glyphFor(String s, double size) {
    switch (s) {
      case 'ATOM':
        return CustomPaint(
          size: Size(size * 0.50, size * 0.50),
          painter: _AtomGlyphPainter(),
        );
      case 'USDT':
        return Text(
          '₮',
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.48,
            fontWeight: FontWeight.w800,
            height: 1.0,
          ),
        );
      default:
        return Text(
          s.length >= 2 ? s.substring(0, 1) : s,
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.42,
            fontWeight: FontWeight.w800,
            height: 1.0,
          ),
        );
    }
  }
}

class _AtomGlyphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final center = Offset(size.width / 2, size.height / 2);
    for (var i = 0; i < 3; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(i * 3.14159 / 3);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: size.width * 0.9,
          height: size.height * 0.34,
        ),
        stroke,
      );
      canvas.restore();
    }
    canvas.drawCircle(center, size.width * 0.08, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}