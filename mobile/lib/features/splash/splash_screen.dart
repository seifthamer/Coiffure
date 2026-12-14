import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/dio_client.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/brand_logo.dart';
import '../../core/widgets/server_status_screens.dart';
import '../auth/auth_controller.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: AppMotion.splash,
  );
  var _checking = false;
  var _unreachable = false;

  @override
  void initState() {
    super.initState();
    _sweep.forward();
    Future<void>.microtask(_boot);
  }

  Future<void> _boot() async {
    if (_checking) return;
    _checking = true;
    final online = await _serverReachable();
    if (!mounted) return;
    if (!online) {
      setState(() {
        _checking = false;
        _unreachable = true;
      });
      return;
    }
    final started = DateTime.now();
    try {
      await ref
          .read(authControllerProvider.notifier)
          .restore()
          .timeout(const Duration(milliseconds: 1700));
    } catch (_) {}
    final elapsed = DateTime.now().difference(started);
    final remain = AppMotion.splash - elapsed;
    if (remain > Duration.zero) {
      await Future<void>.delayed(remain);
    }
    if (!mounted) return;
    ref.read(authControllerProvider.notifier).markReady();
  }

  Future<bool> _serverReachable() async {
    try {
      await ref.read(dioProvider).get<dynamic>('/api/health');
      return true;
    } on DioException catch (error) {
      return fromDio(error).code != 'NETWORK';
    } catch (_) {
      return false;
    }
  }

  Future<void> _retry() async {
    setState(() => _unreachable = false);
    await _boot();
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_unreachable) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: ServerUnreachableView(
              loading: _checking,
              onRetry: _retry,
            ),
          ),
        ),
      );
    }
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final scale = Tween<double>(
      begin: 0.92,
      end: 1,
    ).animate(CurvedAnimation(parent: _sweep, curve: Curves.easeOutCubic));
    return Scaffold(
      backgroundColor: colors.bone,
      body: SafeArea(
        child: Center(
          child: FadeTransition(
            opacity: _sweep,
            child: ScaleTransition(
              scale: scale,
              child: BrandLogo(size: 220, semanticLabel: l10n.logoLabel),
            ),
          ),
        ),
      ),
    );
  }
}
