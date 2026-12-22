import 'package:flutter/material.dart';

import '../../data/format.dart';
import '../../routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_text.dart';
import '../../widgets/widgets.dart';
import 'budgeting_widgets.dart';
import 'trip_controller.dart';

/// 14 Liburan Bali · Kategori.
class TripDetailScreen extends StatelessWidget {
  const TripDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = TripController.instance;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final trip = c.current;
        final categories = TripCategory.values;
        return AppScaffold(
          header: BackHeader(
            title: trip.name,
            description: tripSubtitle(trip),
          ),
          bottom: FixedActions(children: [
            AppButton(
              label: 'Catat item',
              icon: AppIcons.plus,
              onPressed: () =>
                  Navigator.of(context).pushNamed(Routes.addExpense),
            ),
          ]),
          children: [
            _SharedCashHero(trip: trip),
            FinancialRow(
              label: 'Total pengeluaran perjalanan',
              amount: rupiah(trip.totalSpent),
              amountColor: AppColors.textPrimary,
            ),
            const TripTabs(selectedIndex: 0),
            AppCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < categories.length; i++) ...[
                    if (i > 0) const AppDivider(),
                    _CategoryRow(
                      category: categories[i],
                      count: trip.expensesIn(categories[i]).length,
                      total: trip.totalIn(categories[i]),
                      onTap: () => Navigator.of(context).pushNamed(
                        Routes.categoryDetail,
                        arguments: categories[i],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// "Shared cash hero".
class _SharedCashHero extends StatelessWidget {
  const _SharedCashHero({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    Widget detail(String label, int value) => Row(
          children: [
            Expanded(child: Text(label, style: AppText.body)),
            const SizedBox(width: 8),
            Text(rupiah(value), style: AppText.medium(13)),
          ],
        );
    return AppCard(
      borderColor: AppColors.brandPrimary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: gapped([
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(AppIcons.wallet,
                  size: 20, color: AppColors.brandPrimary),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Sisa kas bersama',
                    style:
                        AppText.semiBold(13, color: AppColors.brandPrimary)),
              ),
            ],
          ),
          Text(rupiah(trip.remainingCash),
              style: AppText.bold(32, color: AppColors.brandPrimary)),
          const AppDivider(),
          detail('Terkumpul dari setoran', trip.totalDeposit),
          detail('Terpakai dari kas', trip.spentFromCash),
          if (trip.reserve > 0)
            detail('Disisihkan untuk cadangan', trip.reserve),
        ], 12),
      ),
    );
  }
}

/// "Category row": simbol 38 + nama/jumlah item + total + chevron.
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.count,
    required this.total,
    this.onTap,
  });

  final TripCategory category;
  final int count;
  final int total;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 74),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.brandSubtle,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(category.icon,
                  size: 19, color: AppColors.brandPrimary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(category.label, style: AppText.semiBold(13)),
                  const SizedBox(height: 3),
                  Text(count == 0 ? 'Belum ada item' : '$count item',
                      style:
                          AppText.regular(11, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(rupiah(total), style: AppText.semiBold(13)),
            const SizedBox(width: 12),
            const Icon(AppIcons.chevronRight,
                size: 15, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
