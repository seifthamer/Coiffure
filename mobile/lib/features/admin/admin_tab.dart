import 'package:flutter_riverpod/flutter_riverpod.dart';

final adminTabProvider = StateProvider<int>((ref) => 0);

final teamSegmentProvider = StateProvider<String>((ref) => 'pending');
