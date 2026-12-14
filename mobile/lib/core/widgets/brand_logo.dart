import 'package:flutter/material.dart';

import '../brand/app_brand.dart';
import '../theme/app_colors.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({this.size = 168, this.semanticLabel, super.key});

  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(size * 0.22);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: colors.gold, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: colors.brass.withValues(alpha: 0.28),
            blurRadius: 28,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.2),
        child: Image.asset(
          AppBrand.assetLogo,
          width: size,
          height: size,
          fit: BoxFit.cover,
          alignment: Alignment.center,
          semanticLabel: semanticLabel,
        ),
      ),
    );
  }
}
