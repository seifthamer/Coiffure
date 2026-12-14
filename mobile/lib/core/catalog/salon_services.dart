import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';

const salonServiceCategories = <String>[
  'haircuts',
  'styling',
  'color',
  'treatments',
  'nails',
  'facial',
  'brows',
  'makeup',
  'waxing',
  'spa',
  'bridal',
];

String salonCategoryLabel(AppLocalizations l10n, String category) {
  return switch (category) {
    'styling' => l10n.categoryStyling,
    'color' => l10n.categoryColor,
    'treatments' => l10n.categoryTreatments,
    'nails' => l10n.categoryNails,
    'facial' => l10n.categoryFacial,
    'brows' => l10n.categoryBrows,
    'makeup' => l10n.categoryMakeup,
    'waxing' => l10n.categoryWaxing,
    'spa' => l10n.categorySpa,
    'bridal' => l10n.categoryBridal,
    _ => l10n.categoryHaircuts,
  };
}

IconData salonCategoryIcon(String category) {
  return switch (category) {
    'styling' => Icons.air_rounded,
    'color' => Icons.palette_rounded,
    'treatments' => Icons.water_drop_rounded,
    'nails' => Icons.back_hand_rounded,
    'facial' => Icons.face_retouching_natural_rounded,
    'brows' => Icons.visibility_rounded,
    'makeup' => Icons.brush_rounded,
    'waxing' => Icons.waves_rounded,
    'spa' => Icons.self_improvement_rounded,
    'bridal' => Icons.diamond_rounded,
    _ => Icons.content_cut_rounded,
  };
}

String salonCategoryImage(String category) {
  return switch (category) {
    'styling' => 'assets/images/salon_styling.jpg',
    'color' => 'assets/images/salon_color.jpg',
    'treatments' => 'assets/images/salon_treatments.jpg',
    'nails' => 'assets/images/salon_nails.jpg',
    'facial' => 'assets/images/salon_facial.jpg',
    'brows' => 'assets/images/salon_brows.jpg',
    'makeup' => 'assets/images/salon_makeup.jpg',
    'waxing' => 'assets/images/salon_waxing.jpg',
    'spa' => 'assets/images/salon_spa.jpg',
    'bridal' => 'assets/images/salon_bridal.jpg',
    _ => 'assets/images/salon_haircuts.jpg',
  };
}
