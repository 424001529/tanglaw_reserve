import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// Custom reusable logo widget gamit ang Stack at gradient container para ma-establish agad ang TanglawReserve campus identity.
class TanglawLogo extends StatelessWidget {
  final bool darkBackground;
  final double size;

  const TanglawLogo({
    super.key,
    this.darkBackground = true,
    this.size = 38,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = darkBackground ? Colors.white : AppTheme.ntcNavy;
    final subColor = darkBackground ? Colors.white70 : Colors.black54;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.ntcGold, Color(0xFFF59E0B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          // Gumagamit ng Stack para ipatong ang small indicator dot sa flame icon na sumisimbolo sa NTC Tanglaw.
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                color: AppTheme.ntcNavy,
                size: size * 0.62,
              ),
              Positioned(
                bottom: 4,
                right: 4,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: size * 0.46,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                  color: textColor,
                ),
                children: const [
                  TextSpan(text: 'Tanglaw'),
                  TextSpan(
                    text: 'Reserve',
                    style: TextStyle(color: AppTheme.ntcGold),
                  ),
                ],
              ),
            ),
            Text(
              'NTC CAMPUS FACILITY PORTAL',
              style: TextStyle(
                fontSize: size * 0.22,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                color: subColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}