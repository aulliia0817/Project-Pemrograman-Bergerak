import 'package:flutter/material.dart';

import '../../data/format.dart';
import '../../routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_text.dart';
import '../../widgets/widgets.dart';
import 'trip_controller.dart';

/// 12 Perjalananmu.
class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = TripController.instance;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final active = c.activeTrips;
        final done = c.completedTrips;
        return AppScaffold(
          bottom: const AppBottomNav(currentIndex: 0),
          children: [
            Text('SPLIT BUDGETING',
                style: AppText.bold(12, color: AppColors.brandPrimary)),
            Text('Perjalananmu', style: AppText.pageTitle),
            Text('Nikmati perjalanannya. Atur uang bersamanya di sini.',
                style: AppText.regular(14, color: AppColors.textSecondary)),
            AppButton(
              label: 'Buat perjalanan baru',
              icon: AppIcons.plus,
              onPressed: () =>
                  Navigator.of(context).pushNamed(Routes.createTrip),
            ),
            if (active.isNotEmpty) const SectionHeading('Sedang berjalan'),
            for (final t in active)
              _TripCard(
                trip: t,
                onTap: () {
                  c.open(t);
                  Navigator.of(context).pushNamed(Routes.tripDetail);
                },
              ),
            if (done.isNotEmpty) const SectionHeading('Selesai'),
            for (final t in done)
              _TripCard(
                trip: t,
                onTap: () => showInfo(context,
                    '${t.name} sudah selesai. Total pengeluaran ${rupiah(t.totalSpent)}.'),
              ),
          ],
        );
      },
    );
  }
}

/// "Active trip card" / "Completed trip card".
class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip, this.onTap});

  final Trip trip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final active = !trip.completed;
    return AppCard(
      onTap: onTap,
      borderColor: active ? AppColors.brandPrimary : AppColors.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: gapped([
          Row(
            children: [
              Expanded(child: Text(trip.name, style: AppText.bold(18))),
              const SizedBox(width: 8),
              StatusBadge(active ? 'Aktif' : 'Selesai',
                  tone: active ? BadgeTone.success : BadgeTone.neutral),
              const SizedBox(width: 8),
              const Icon(AppIcons.chevronRight,
                  size: 18, color: AppColors.textSecondary),
            ],
          ),
          Text(tripSubtitle(trip), style: AppText.body),
          if (active)
            Align(
              alignment: Alignment.centerLeft,
              child: AvatarStack(people: trip.participants),
            ),
          const AppDivider(),
          if (active)
            FinancialRow(
              label: 'Sisa kas bersama',
              amount: rupiah(trip.remainingCash),
              emphasized: true,
            )
          else
            Row(
              children: [
                Expanded(
                    child: Text('Total pengeluaran', style: AppText.body)),
                const SizedBox(width: 8),
                Text(rupiah(trip.totalSpent), style: AppText.medium(13)),
              ],
            ),
        ], 12),
      ),
    );
  }
}
