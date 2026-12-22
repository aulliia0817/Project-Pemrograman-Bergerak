import 'package:flutter/material.dart';

import '../../data/format.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_text.dart';
import '../../widgets/widgets.dart';
import 'budgeting_widgets.dart';
import 'trip_controller.dart';

/// 18b Akhiri · Semua beres.
class EndTripDoneScreen extends StatelessWidget {
  const EndTripDoneScreen({super.key});

  void _finish(BuildContext context) {
    final c = TripController.instance;
    final name = c.current.name;
    showInfo(context, '$name sudah diakhiri.');
    c.completeCurrent();
    AppBottomNav.goTo(context, 0);
  }

  @override
  Widget build(BuildContext context) {
    final c = TripController.instance;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final trip = c.current;
        final settlements = trip.settlements;
        final total = settlements.length;
        return AppScaffold(
          header: const BackHeader(title: 'Akhiri perjalanan'),
          bottom: FixedActions(
            note: 'Semua orang sudah beres. Perjalanan siap diakhiri.',
            children: [
              AppButton(
                label: 'Akhiri perjalanan',
                onPressed: () => _finish(context),
              ),
            ],
          ),
          children: [
            // "Settled refund summary"
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.brandSubtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: gapped([
                  Row(
                    children: [
                      Expanded(
                        child: Text('Dana yang dikembalikan',
                            style: AppText.regular(12,
                                color: AppColors.brandPrimary)),
                      ),
                      const SizedBox(width: 8),
                      Text(rupiah(trip.totalReturned),
                          style: AppText.bold(24)),
                    ],
                  ),
                  ...refundBreakdownRows(trip),
                ], 7),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('$total dari $total orang sudah beres',
                    style: AppText.semiBold(13, color: AppColors.successText)),
                const SizedBox(height: 6),
                const ProgressTrack(value: 1),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: gapped([
                for (final s in settlements) _SettledPersonCard(settlement: s),
              ], 8),
            ),
          ],
        );
      },
    );
  }
}

/// "Settled person card".
class _SettledPersonCard extends StatelessWidget {
  const _SettledPersonCard({required this.settlement});

  final Settlement settlement;

  @override
  Widget build(BuildContext context) {
    final s = settlement;
    return AppCard(
      padding: const EdgeInsets.all(12),
      shadow: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Avatar(person: s.person, size: 28),
              const SizedBox(width: 8),
              Expanded(child: Text(s.person.name, style: AppText.bold(13))),
              const SizedBox(width: 8),
              Text(s.verb,
                  style: AppText.regular(11, color: AppColors.textSecondary)),
              const SizedBox(width: 8),
              Text(rupiah(s.amount),
                  style: AppText.bold(15, color: AppColors.brandPrimary)),
              const SizedBox(width: 8),
              const Icon(AppIcons.circleCheck,
                  size: 18, color: AppColors.successText),
            ],
          ),
          const SizedBox(height: 5),
          Text('${s.detail} · ${s.doneLabel}',
              style: AppText.regular(11, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
