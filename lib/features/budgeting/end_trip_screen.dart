import 'package:flutter/material.dart';

import '../../data/format.dart';
import '../../routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_text.dart';
import '../../widgets/widgets.dart';
import 'budgeting_widgets.dart';
import 'trip_controller.dart';

/// 18a Akhiri perjalanan. Setelah semua orang ditandai beres, layar
/// berpindah ke 18b (Semua beres).
class EndTripScreen extends StatelessWidget {
  const EndTripScreen({super.key});

  void _goDone(BuildContext context) =>
      Navigator.of(context).pushReplacementNamed(Routes.endTripDone);

  void _mark(BuildContext context, Settlement s) {
    final c = TripController.instance;
    c.toggleSettled(s.id);
    if (c.current.allSettled) _goDone(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = TripController.instance;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final trip = c.current;
        final settlements = trip.settlements;
        final done = trip.settledCount;
        final total = settlements.length;
        final payers = [
          for (final s in settlements)
            if (s.pays) s.person.name,
        ];
        final allDone = trip.allSettled;
        return AppScaffold(
          header: BackHeader(title: 'Akhiri perjalanan', description: trip.name),
          bottom: FixedActions(
            note: allDone
                ? null
                : 'Tombol aktif setelah semua orang ditandai beres.',
            children: [
              if (allDone)
                AppButton(
                  label: 'Akhiri perjalanan',
                  onPressed: () => _goDone(context),
                )
              else
                const _DisabledButton(label: 'Akhiri perjalanan'),
            ],
          ),
          children: [
            const TripTabs(selectedIndex: 2),
            AppCard(
              borderColor: AppColors.brandPrimary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: gapped([
                  Text('Dana yang dikembalikan',
                      style:
                          AppText.regular(13, color: AppColors.brandPrimary)),
                  Text(rupiah(trip.totalReturned), style: AppText.bold(30)),
                  ...refundBreakdownRows(trip),
                ], 12),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('$done dari $total orang sudah beres',
                    style: AppText.semiBold(13, color: AppColors.brandPrimary)),
                const SizedBox(height: 8),
                ProgressTrack(value: total == 0 ? 1 : done / total),
              ],
            ),
            InfoBanner(payers.isEmpty
                ? 'Sisa kas langsung dikembalikan ke setiap orang sesuai saldonya.'
                : '${payers.join(', ')} menyetor dulu supaya dananya cukup, '
                    'lalu yang lain menerima pengembalian.'),
            for (final s in settlements)
              _SettlementCard(
                settlement: s,
                settled: trip.settledIds.contains(s.id),
                onToggle: () => _mark(context, s),
              ),
          ],
        );
      },
    );
  }
}

/// "Settlement card".
class _SettlementCard extends StatelessWidget {
  const _SettlementCard({
    required this.settlement,
    required this.settled,
    required this.onToggle,
  });

  final Settlement settlement;
  final bool settled;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final s = settlement;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: gapped([
          Row(
            children: [
              Avatar(person: s.person, size: 32),
              const SizedBox(width: 10),
              Expanded(child: Text(s.person.name, style: AppText.bold(14))),
              if (settled)
                const Icon(AppIcons.circleCheck,
                    size: 18, color: AppColors.successText),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(s.verb, style: AppText.body)),
              const SizedBox(width: 8),
              Text(
                rupiah(s.amount),
                style: AppText.bold(19,
                    color: s.pays
                        ? AppColors.dangerText
                        : AppColors.brandPrimary),
              ),
            ],
          ),
          Text(s.detail, style: AppText.caption),
          if (settled)
            AppButton.secondary(
              label: '${s.doneLabel} · Batalkan',
              icon: AppIcons.check,
              onPressed: onToggle,
            )
          else
            AppButton.secondary(
              label: s.pays
                  ? 'Tandai sudah menyetor'
                  : 'Tandai sudah dikembalikan',
              onPressed: onToggle,
            ),
        ], 12),
      ),
    );
  }
}

/// "SplitMate/Button/05": tombol nonaktif abu-abu (#E4E9E7).
class _DisabledButton extends StatelessWidget {
  const _DisabledButton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFE4E9E7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.black),
      ),
      child: Text(label,
          style: AppText.label(14, FontWeight.w600,
              color: AppColors.textSecondary)),
    );
  }
}
