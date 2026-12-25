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
  'permanent',
  'coiffure',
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
    'permanent' => l10n.categoryPermanent,
    'coiffure' => l10n.categoryCoiffure,
    _ => l10n.categoryHaircuts,
  };
}

const salonCategorySections = <String, List<String>>{
  'permanent': ['piercing', 'permanentMakeup'],
  'coiffure': ['hairStyling', 'hairTreatments', 'hairCuts'],
};

List<String> salonSectionsFor(String category) {
  return salonCategorySections[category] ?? const [];
}

int salonSectionRank(String section) {
  return switch (section) {
    'piercing' || 'hairStyling' => 0,
    'permanentMakeup' || 'hairTreatments' => 1,
    'hairCuts' => 2,
    _ => 3,
  };
}

String salonSectionLabel(AppLocalizations l10n, String section) {
  return switch (section) {
    'permanentMakeup' => l10n.sectionPermanentMakeup,
    'hairStyling' => l10n.sectionHairStyling,
    'hairTreatments' => l10n.sectionHairTreatments,
    'hairCuts' => l10n.sectionHairCuts,
    _ => l10n.sectionPiercing,
  };
}

int compareSalonServices({
  required String section,
  required int sortOrder,
  required String name,
  required String otherSection,
  required int otherSortOrder,
  required String otherName,
}) {
  final bySection = salonSectionRank(section).compareTo(
    salonSectionRank(otherSection),
  );
  if (bySection != 0) return bySection;
  final byOrder = sortOrder.compareTo(otherSortOrder);
  if (byOrder != 0) return byOrder;
  return name.compareTo(otherName);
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
    'permanent' => Icons.colorize_rounded,
    'coiffure' => Icons.content_cut_rounded,
    _ => Icons.content_cut_rounded,
  };
}

String salonServiceImage({required String image, required String category}) {
  final name = image.trim();
  final safe = RegExp(r'^[a-z0-9_]+\.(jpg|jpeg|png|webp)$').hasMatch(name);
  if (safe) return 'assets/images/$name';
  return salonCategoryImage(category);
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
    'permanent' => 'assets/images/salon_makeup.jpg',
    _ => 'assets/images/salon_haircuts.jpg',
  };
}
