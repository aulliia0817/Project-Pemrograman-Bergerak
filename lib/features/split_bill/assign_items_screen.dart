import 'package:flutter/material.dart';

import '../../data/format.dart';
import '../../routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/widgets.dart';
import 'split_bill_controller.dart';

/// 07 Bagi item — siapa yang membayar dan siapa menanggung tiap item.
class AssignItemsScreen extends StatelessWidget {
  const AssignItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = SplitBillController.instance;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final people = c.participants;
        final ready = c.allItemsAssigned;
        return AppScaffold(
          header: const BackHeader(title: 'Bagi item', step: 4),
          bottom: FixedActions(
            children: [
              AppButton(
                label: 'Lihat ringkasan',
                onPressed: ready
                    ? () => Navigator.of(context).pushNamed(Routes.billSummary)
                    : null,
              ),
            ],
          ),
          children: [
            const SectionHeading('Dibayar oleh'),
            ChipWrap(
              children: [
                for (final p in people)
                  AppChoiceChip(
                    label: p.name,
                    selected: c.payer?.id == p.id,
                    onTap: () => c.setPayer(p.id),
                  ),
              ],
            ),
            Text(
              'Pilih siapa yang ikut menanggung tiap item. Item untuk beberapa orang dibagi rata.',
              style: AppText.body,
            ),
            Row(
              children: [
                Expanded(
                  child: Text('Bagi rata semua item',
                      style: AppText.semiBold(14)),
                ),
                const SizedBox(width: 12),
                AppToggle(value: c.equalSplit, onChanged: c.setEqualSplit),
              ],
            ),
            for (final item in c.items)
              AppCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.qty > 1
                                ? '${item.name} x${item.qty}'
                                : item.name,
                            style: AppText.semiBold(14),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(rupiah(item.total), style: AppText.semiBold(14)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 18,
                      runSpacing: 12,
                      children: [
                        for (final p in people)
                          PersonChoice(
                            person: p,
                            selected: c.isAssigned(item.id, p.id),
                            onTap: () => c.toggleAssignment(item.id, p.id),
                          ),
                      ],
                    ),
                    if (c.assigneesOf(item.id).isEmpty) ...[
                      const SizedBox(height: 8),
                      Text('Pilih minimal satu orang.',
                          style: AppText.regular(12,
                              color: AppColors.dangerText)),
                    ],
                  ],
                ),
              ),
            if (c.tax > 0)
              InfoBanner('${c.taxLabel} dibagi sesuai porsi tiap orang.'),
          ],
        );
      },
    );
  }
}
