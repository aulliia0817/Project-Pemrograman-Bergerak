import 'package:flutter/material.dart';

import '../../data/format.dart';
import '../../data/people.dart';
import '../../routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/widgets.dart';
import 'split_bill_controller.dart';

/// 09 Status pembayaran — tandai siapa yang sudah membayar ke pembayar.
class PaymentStatusScreen extends StatelessWidget {
  const PaymentStatusScreen({super.key});

  void _backToStart(BuildContext context) {
    Navigator.of(context).popUntil(
      (route) => route.settings.name == Routes.splitBill || route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = SplitBillController.instance;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final payer = c.payer;
        final payerName = payer == null
            ? 'pembayar'
            : (payer.isMe ? 'kamu' : payer.name);
        final friends = c.friends;
        final owed = c.owedTotal;
        final collected = c.collectedTotal;
        return AppScaffold(
          header: const BackHeader(title: 'Status pembayaran'),
          bottom: FixedActions(
            children: [
              AppButton.secondary(
                label: 'Kembali ke awal',
                onPressed: () => _backToStart(context),
              ),
            ],
          ),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(c.title, style: AppText.bold(22)),
                const SizedBox(height: 4),
                Text('Dibayar oleh $payerName',
                    style: AppText.regular(13,
                        color: AppColors.textSecondary)),
              ],
            ),
            AppCard(
              borderColor: AppColors.brandPrimary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: gapped([
                  Text('Terkumpul untuk $payerName',
                      style:
                          AppText.regular(13, color: AppColors.brandPrimary)),
                  Text(rupiah(collected), style: AppText.bold(28)),
                  Text('dari ${rupiah(owed)}', style: AppText.caption),
                  ProgressTrack(value: owed <= 0 ? 1.0 : collected / owed),
                  Text(
                    '${c.paidFriendCount} dari ${c.friendCount} orang sudah membayar',
                    style: AppText.semiBold(12, color: AppColors.brandPrimary),
                  ),
                ], 12),
              ),
            ),
            for (final p in friends)
              _PaymentCard(
                person: p,
                amount: c.totalOf(p.id),
                paid: c.isPaid(p.id),
                onChanged: (paid) => c.setPaid(p.id, paid),
              ),
            InfoBanner(
                'Tandai tiap orang setelah dia membayar langsung ke $payerName.'),
          ],
        );
      },
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.person,
    required this.amount,
    required this.paid,
    required this.onChanged,
  });

  final Person person;
  final double amount;
  final bool paid;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Avatar(person: person, size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(person.name, style: AppText.semiBold(14)),
                    const SizedBox(height: 3),
                    Text(rupiah(amount), style: AppText.bold(15)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              StatusBadge(
                paid ? 'Lunas' : 'Belum bayar',
                tone: paid ? BadgeTone.success : BadgeTone.warning,
              ),
            ],
          ),
          const SizedBox(height: 12),
          SegmentedControl(
            options: const ['Lunas', 'Belum bayar'],
            selectedIndex: paid ? 0 : 1,
            onChanged: (i) => onChanged(i == 0),
          ),
        ],
      ),
    );
  }
}
