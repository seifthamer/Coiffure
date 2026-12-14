import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/models/user_profile.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/sb_refresh.dart';
import '../../core/widgets/sb_card.dart';
import '../../core/widgets/sb_chip.dart';
import '../../core/widgets/sb_prompt.dart';
import '../../core/widgets/navigation_chrome.dart';
import '../../core/widgets/shimmer.dart';
import '../../core/widgets/sb_toast.dart';
import '../auth/auth_repository.dart';
import '../employee/employee_shell.dart';
import '../staff/staff_actions.dart';
import 'add_employee_sheet.dart';
import 'admin_repository.dart';
import 'admin_tab.dart';

class TeamScreen extends ConsumerStatefulWidget {
  const TeamScreen({super.key});

  @override
  ConsumerState<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends ConsumerState<TeamScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = ref.watch(teamSegmentProvider);
    final pending = ref.watch(teamProvider('pending'));
    final active = ref.watch(teamProvider('active'));
    final disabled = ref.watch(teamProvider('disabled'));
    final team = switch (status) {
      'active' => active,
      'disabled' => disabled,
      _ => pending,
    };
    final salons = ref.watch(salonsProvider);
    final salonCount = salons.asData?.value.length ?? 0;
    return Scaffold(
      appBar: StaffAppBar(
        title: l10n.navTeam,
        actions: [
          IconButton(
            tooltip: l10n.addEmployee,
            onPressed: () => showAddEmployeeSheet(context, ref),
            icon: const Icon(Icons.person_add_alt_rounded),
            constraints: const BoxConstraints(
              minWidth: AppLayout.minTarget,
              minHeight: AppLayout.minTarget,
            ),
          ),
        ],
      ),
      body: StaffPage(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpace.sm,
                AppSpace.sm,
                AppSpace.sm,
                AppSpace.xs,
              ),
              child: _Segments(
                selected: status,
                counts: {
                  'pending': pending.asData?.value.length,
                  'active': active.asData?.value.length,
                  'disabled': disabled.asData?.value.length,
                },
                onChanged: (value) =>
                    ref.read(teamSegmentProvider.notifier).state = value,
              ),
            ),
            Expanded(
              child: team.when(
                loading: () => const BookingRowSkeleton(),
                error: (error, _) => SbRefreshBox(
                  onRefresh: _reloadTeam,
                  child: ErrorView(
                    message: apiErrorText(l10n, error),
                    onRetry: () => ref.invalidate(teamProvider(status)),
                  ),
                ),
                data: (items) {
                  if (items.isEmpty) {
                    return SbRefreshBox(
                      onRefresh: _reloadTeam,
                      child: EmptyState(
                        title: l10n.noEmployeesTitle,
                        body: l10n.noEmployeesBody,
                      ),
                    );
                  }
                  final cities = salons.maybeWhen(
                    data: (places) => {
                      for (final place in places) place.id: place.city,
                    },
                    orElse: () => const <String, String>{},
                  );
                  return SbRefresh(
                    onRefresh: _reloadTeam,
                    child: ListView.separated(
                      physics: sbRefreshPhysics,
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpace.sm,
                        0,
                        AppSpace.sm,
                        AppSpace.lg,
                      ),
                      itemCount: items.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpace.sm),
                      itemBuilder: (context, index) {
                        final person = items[index];
                        final places = [
                          for (final id in person.locationIds)
                            if (cities[id] != null) cities[id]!,
                        ];
                        return _MemberCard(
                          person: person,
                          places: places,
                          status: status,
                          onOpen: () =>
                              context.push('/admin/employee/${person.id}'),
                          onEdit: () => showAddEmployeeSheet(
                            context,
                            ref,
                            person: person,
                          ),
                          onDelete: () => _delete(person),
                          onStatus: (next) => _set(person, next),
                          onAssign: salonCount > 1
                              ? () => _assign(person)
                              : null,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _reloadTeam() async {
    final pending = ref.refresh(teamProvider('pending').future);
    final active = ref.refresh(teamProvider('active').future);
    final disabled = ref.refresh(teamProvider('disabled').future);
    final salons = ref.refresh(salonsProvider.future);
    await pending;
    await active;
    await disabled;
    await salons;
  }

  Future<void> _delete(UserProfile person) async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmAction(context, title: l10n.deleteEmployeeTitle);
    if (!ok || !mounted) return;
    try {
      await ref.read(adminRepositoryProvider).deleteEmployee(person.id);
      buzz();
      ref.invalidate(teamProvider('pending'));
      ref.invalidate(teamProvider('active'));
      ref.invalidate(teamProvider('disabled'));
      ref.invalidate(dashboardProvider);
    } on ApiException catch (error) {
      if (!mounted) return;
      showSbToast(context, apiErrorText(l10n, error), kind: SbToastKind.error);
    }
  }

  Future<void> _set(UserProfile person, String status) async {
    final l10n = AppLocalizations.of(context);
    if (status == 'disabled') {
      final ok = await confirmAction(context, title: l10n.confirmStatus);
      if (!ok || !mounted) return;
    }
    try {
      await ref
          .read(adminRepositoryProvider)
          .updateEmployee(person.id, status: status);
      buzz();
      ref.invalidate(teamProvider(ref.read(teamSegmentProvider)));
      ref.invalidate(dashboardProvider);
    } on ApiException catch (error) {
      if (!mounted) return;
      showSbToast(context, apiErrorText(l10n, error), kind: SbToastKind.error);
    }
  }

  Future<void> _assign(UserProfile person) async {
    final l10n = AppLocalizations.of(context);
    final salons = await ref.read(salonsProvider.future);
    if (!mounted) return;
    final selected = {...person.locationIds};
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return SbPrompt(
          icon: Icons.storefront_rounded,
          title: l10n.assignSalons,
          confirmLabel: l10n.save,
          cancelLabel: l10n.cancel,
          child: StatefulBuilder(
            builder: (context, setLocal) {
              return Wrap(
                spacing: AppSpace.xs,
                runSpacing: AppSpace.xs,
                children: [
                  for (final salon in salons)
                    SbChip(
                      label: salon.name,
                      selected: selected.contains(salon.id),
                      onTap: () => setLocal(() {
                        if (!selected.add(salon.id)) selected.remove(salon.id);
                      }),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
    if (ok != true) return;
    await ref
        .read(adminRepositoryProvider)
        .updateEmployee(person.id, locationIds: selected.toList());
    buzz();
    ref.invalidate(teamProvider(ref.read(teamSegmentProvider)));
  }
}

class _Segments extends StatelessWidget {
  const _Segments({
    required this.selected,
    required this.counts,
    required this.onChanged,
  });

  final String selected;
  final Map<String, int?> counts;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final tabs = [
      ('pending', l10n.pendingTab),
      ('active', l10n.activeTab),
      ('disabled', l10n.disabledTab),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        border: Border.all(color: colors.mist),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpace.xs / 2),
        child: Row(
          children: [
            for (final tab in tabs)
              Expanded(
                child: _Segment(
                  label: tab.$2,
                  count: counts[tab.$1],
                  selected: selected == tab.$1,
                  onTap: () => onChanged(tab.$1),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      selected: selected,
      label: count == null ? label : '$label $count',
      child: Material(
        color: selected ? colors.brass : colors.surface.withValues(alpha: 0),
        borderRadius: BorderRadius.circular(AppRadius.chip),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.chip),
          onTap: onTap,
          child: AnimatedContainer(
            duration: reduce ? Duration.zero : AppMotion.fast,
            constraints: const BoxConstraints(minHeight: AppLayout.minTarget),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpace.xs,
              vertical: AppSpace.xs,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: selected ? colors.ink : colors.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  count == null ? '–' : '$count',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: selected ? colors.ink : colors.brass,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.person,
    required this.places,
    required this.status,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
    required this.onStatus,
    this.onAssign,
  });

  final UserProfile person;
  final List<String> places;
  final String status;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<String> onStatus;
  final VoidCallback? onAssign;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final quiet = Theme.of(context).textTheme.bodySmall;
    return SbCard(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Initials(name: person.fullName),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      person.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      person.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: quiet,
                    ),
                    Text(
                      switch (status) {
                        'active' => l10n.activeTab,
                        'disabled' => l10n.disabledTab,
                        _ => l10n.pendingTab,
                      },
                      style: quiet?.copyWith(
                        color: switch (status) {
                          'active' => colors.moss,
                          'disabled' => colors.clay,
                          _ => colors.brass,
                        },
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.editEmployee,
                onPressed: onEdit,
                icon: Icon(Icons.edit_rounded, color: colors.brass),
                constraints: const BoxConstraints(
                  minWidth: AppLayout.minTarget,
                  minHeight: AppLayout.minTarget,
                ),
              ),
              IconButton(
                tooltip: l10n.delete,
                onPressed: onDelete,
                icon: Icon(Icons.delete_outline_rounded, color: colors.clay),
                constraints: const BoxConstraints(
                  minWidth: AppLayout.minTarget,
                  minHeight: AppLayout.minTarget,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          Text(person.phone, style: Theme.of(context).textTheme.bodyMedium),
          if (places.isNotEmpty) ...[
            const SizedBox(height: AppSpace.xs),
            Text(
              places.join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: quiet?.copyWith(color: colors.brass),
            ),
          ],
          const SizedBox(height: AppSpace.sm),
          Row(
            children: [
              Expanded(
                child: _Action(
                  label: status == 'active'
                      ? l10n.disable
                      : status == 'pending'
                      ? l10n.approve
                      : l10n.reactivate,
                  tone: status == 'active' ? colors.clay : colors.moss,
                  onPressed: () =>
                      onStatus(status == 'active' ? 'disabled' : 'active'),
                ),
              ),
              if (onAssign != null) ...[
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: _Action(
                    label: l10n.assignSalons,
                    tone: colors.brass,
                    onPressed: onAssign!,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    final letters = parts.isEmpty
        ? '·'
        : parts.length == 1
        ? parts.first.characters.first
        : '${parts.first.characters.first}${parts.last.characters.first}';
    return Container(
      width: AppLayout.minTarget,
      height: AppLayout.minTarget,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colors.brass, width: 2),
        color: colors.brass.withValues(alpha: 0.16),
      ),
      child: Text(
        letters.toUpperCase(),
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(color: colors.brass),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.label,
    required this.tone,
    required this.onPressed,
  });

  final String label;
  final Color tone;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: tone,
        backgroundColor: tone.withValues(alpha: 0.12),
        minimumSize: const Size(AppLayout.minTarget, AppLayout.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          side: BorderSide(color: tone.withValues(alpha: 0.4)),
        ),
      ),
      onPressed: onPressed,
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
      ),
    );
  }
}
