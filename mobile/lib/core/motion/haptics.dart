import 'package:flutter/services.dart';

class HapticsGate {
  static bool enabled = true;
}

void buzz() {
  if (!HapticsGate.enabled) return;
  HapticFeedback.mediumImpact();
}

void tick() {
  if (!HapticsGate.enabled) return;
  HapticFeedback.selectionClick();
}
