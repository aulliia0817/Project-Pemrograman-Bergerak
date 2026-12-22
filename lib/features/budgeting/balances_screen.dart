import 'package:flutter/material.dart';

import '../../data/format.dart';
import '../../routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/widgets.dart';
import 'budgeting_widgets.dart';
import 'trip_controller.dart';

/// 17 Saldo per orang.
class BalancesScreen extends StatelessWidget {
  const BalancesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = TripController.instance;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final trip = c.current;
        return AppScaffold(
          header: BackHeader(title: trip.name, description: tripSubtitle(trip)),
          bottom: FixedActions(children: [
            AppButton(
              label: 'Lanjut akhiri perjalanan',
              onPressed: () =>
                  Navigator.of(context).pushReplacementNamed(Routes.endTrip),
            ),
          ]),
          children: [
            const TripTabs(selectedIndex: 1),
            Text('Saldo per orang', style: AppText.screenTitle),
            const InfoBanner(
                'Saldo = setoran + talangan - bagian pengeluaran. Angka plus '
                'berarti akan menerima, angka minus berarti perlu menyetor.'),
            for (final b in trip.balances) _PersonBalanceCard(balance: b),
          ],
        );
      },
    );
  }
}

/// "Person balance card".
class _PersonBalanceCard extends StatelessWidget {
  const _PersonBalanceCard({required this.balance});

  final PersonBalance balance;

  @override
  Widget build(BuildContext context) {
    final net = balance.net;
    final (String badge, BadgeTone tone, Color color) = net > 0
        ? ('Akan menerima', BadgeTone.success, AppColors.successText)
        : net < 0
            ? ('Perlu menyetor', BadgeTone.danger, AppColors.dangerText)
            : ('Sudah pas', BadgeTone.neutral, AppColors.textPrimary);

    Widget detail(String label, String value) => Row(
          children: [
            Expanded(child: Text(label, style: AppText.body)),
            const SizedBox(width: 8),
            Text(value, style: AppText.medium(13)),
          ],
        );

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: gapped([
          Row(
            children: [
              Avatar(person: balance.person),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(balance.person.name, style: AppText.bold(14)),
                    const SizedBox(height: 4),
                    StatusBadge(badge, tone: tone),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(rupiah(net, signed: true),
                  style: AppText.bold(20, color: color)),
            ],
          ),
          const AppDivider(),
          detail('Setoran', rupiah(balance.deposit)),
          detail('Menalangi', rupiah(balance.paidPersonally)),
          detail('Bagian pengeluaran', rupiah(-balance.share)),
          if (balance.refunded > 0)
            detail('Sudah dikembalikan', rupiah(-balance.refunded)),
        ], 12),
      ),
    );
  }
}
