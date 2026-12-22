import 'package:flutter/material.dart';

import '../../data/format.dart';
import '../../routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_text.dart';
import '../../widgets/widgets.dart';
import 'split_bill_controller.dart';

/// 03 Split Bill — pilih cara membuat tagihan + tagihan berjalan.
class SplitBillScreen extends StatelessWidget {
  const SplitBillScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = SplitBillController.instance;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final running =
            c.billSummaries.where((b) => !b.finished).take(3).toList();
        return AppScaffold(
          bottom: const AppBottomNav(currentIndex: 0),
          children: [
            Text('TAGIHAN SEKALI BAYAR',
                style: AppText.bold(12, color: AppColors.brandPrimary)),
            Text('Split Bill', style: AppText.pageTitle),
            Text(
              'Bagi tagihan dengan teman dan pantau siapa yang sudah bayar.',
              style: AppText.regular(14, color: AppColors.textSecondary),
            ),
            const SectionHeading('Buat tagihan baru'),
            ModeChoiceCard(
              icon: AppIcons.scanLine,
              title: 'Scan struk',
              description: 'Foto atau unggah struk, item dibaca otomatis.',
              highlighted: true,
              onTap: () => Navigator.of(context).pushNamed(Routes.scanReceipt),
            ),
            ModeChoiceCard(
              icon: AppIcons.squarePen,
              title: 'Input manual',
              description: 'Masukkan nominal tanpa struk.',
              onTap: () => Navigator.of(context).pushNamed(Routes.manualInput),
            ),
            const InfoBanner(
                'Dari struk jadi patungan yang jelas. Semua tahu bagiannya, semua tenang.'),
            SectionHeading(
              'Tagihan berjalan',
              action: 'Lihat semua',
              onAction: () => AppBottomNav.goTo(context, 1),
            ),
            if (running.isEmpty)
              Text('Belum ada tagihan berjalan.',
                  textAlign: TextAlign.center, style: AppText.body),
            for (final b in running)
              HistoryCard(
                title: b.title,
                badge: 'Tagihan',
                status:
                    '${b.paidCount} dari ${b.friendCount} teman sudah bayar',
                statusColor: AppColors.warningText,
                amount: rupiah(b.total),
                people: b.people,
                onTap: () {
                  c.openBill(b.id);
                  Navigator.of(context).pushNamed(Routes.paymentStatus);
                },
              ),
          ],
        );
      },
    );
  }
}
