import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/sb_refresh.dart';
import '../../core/widgets/shimmer.dart';
import '../employee/employee_shell.dart';
import 'admin_repository.dart';
import 'clients_section.dart';

class ClientsScreen extends ConsumerWidget {
  const ClientsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final clients = ref.watch(clientsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.clientsTitle)),
      body: StaffPage(
        child: clients.when(
          loading: () => const Padding(
            padding: EdgeInsetsDirectional.all(AppSpace.sm),
            child: BookingRowSkeleton(),
          ),
          error: (error, _) => SbRefreshBox(
            onRefresh: () async {
              await holdRefresh(ref.refresh(clientsProvider.future));
            },
            child: ErrorView(
              message: apiErrorText(l10n, error),
              onRetry: () => ref.invalidate(clientsProvider),
            ),
          ),
          data: (items) {
            if (items.isEmpty) {
              return SbRefreshBox(
                onRefresh: () async {
                  await holdRefresh(ref.refresh(clientsProvider.future));
                },
                child: EmptyState(
                  title: l10n.noClientsTitle,
                  body: l10n.noClientsBody,
                  icon: Icons.people_alt_rounded,
                ),
              );
            }
            final recent = [...items]..sort(SalonClient.byRecent);
            return SbRefresh(
              onRefresh: () async {
                await holdRefresh(ref.refresh(clientsProvider.future));
              },
              child: ListView.separated(
                physics: sbRefreshPhysics,
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpace.sm,
                  AppSpace.sm,
                  AppSpace.sm,
                  AppSpace.lg,
                ),
                itemCount: recent.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpace.xs),
                itemBuilder: (context, index) =>
                    ClientRow(client: recent[index]),
              ),
            );
          },
        ),
      ),
    );
  }
}
