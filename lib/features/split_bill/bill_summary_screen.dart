import 'package:flutter/material.dart';

import '../../data/format.dart';
import '../../data/people.dart';
import '../../routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/widgets.dart';
import 'split_bill_controller.dart';

/// 08 Ringkasan — total tagihan + bagian tiap orang.
class BillSummaryScreen extends StatelessWidget {
  const BillSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = SplitBillController.instance;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final payer = c.payer;
        return AppScaffold(
          header: const BackHeader(title: 'Ringkasan', step: 5),
          bottom: FixedActions(
            children: [
              AppButton(
                label: 'Lihat status pembayaran',
                onPressed: () =>
                    Navigator.of(context).pushNamed(Routes.paymentStatus),
              ),
              AppButton.secondary(
                label: 'Ubah pembagian',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
          children: [
            _TotalHero(total: c.total, payer: payer),
            const SectionHeading('Bagian tiap orang'),
            for (final p in c.participants)
              _PersonSummaryCard(
                person: p,
                itemShare: c.itemShareOf(p.id),
                taxShare: c.taxShareOf(p.id),
                total: c.totalOf(p.id),
                payer: payer,
              ),
          ],
        );
      },
    );
  }
}

/// "Bill total hero": latar brand/deep.
class _TotalHero extends StatelessWidget {
  const _TotalHero({required this.total, required this.payer});

  final int total;
  final Person? payer;

  @override
  Widget build(BuildContext context) {
    final payer = this.payer;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.brandDeep,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: gapped([
          Text('Total tagihan',
              style: AppText.regular(13, color: AppColors.heroCaption)),
          Text(rupiah(total), style: AppText.heroTitle),
          if (payer != null)
            Row(
              children: [
                Avatar(person: payer, size: 28),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    payer.isMe
                        ? 'Dibayar di muka oleh kamu'
                        : 'Dibayar di muka oleh ${payer.name}',
                    style: AppText.regular(12, color: AppColors.white),
                  ),
                ),
              ],
            ),
        ], 8),
      ),
    );
  }
}

class _PersonSummaryCard extends StatelessWidget {
  const _PersonSummaryCard({
    required this.person,
    required this.itemShare,
    required this.taxShare,
    required this.total,
    required this.payer,
  });

  final Person person;
  final double itemShare;
  final double taxShare;
  final double total;
  final Person? payer;

  @override
  Widget build(BuildContext context) {
    final isPayer = payer != null && payer!.id == person.id;
    final breakdown = taxShare.round() > 0
        ? '${rupiah(itemShare)} + pajak ${rupiah(taxShare)} = ${rupiah(total)}'
        : rupiah(itemShare);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: gapped([
          Row(
            children: [
              Avatar(person: person, size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Text(person.name, style: AppText.semiBold(14)),
              ),
              const SizedBox(width: 10),
              Text(rupiah(total), style: AppText.bold(14)),
            ],
          ),
          Text(breakdown, style: AppText.caption),
          if (isPayer)
            const StatusBadge('Membayar di muka', tone: BadgeTone.success)
          else if (payer != null)
            StatusBadge('Bayar ke ${payer!.name}', tone: BadgeTone.neutral),
        ], 12),
      ),
    );
  }
}
