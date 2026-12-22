import 'package:flutter/material.dart';

import '../../data/format.dart';
import '../../routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_text.dart';
import '../../widgets/widgets.dart';
import 'split_bill_controller.dart';
import 'split_bill_widgets.dart';

/// 05 Periksa item — hasil pembacaan struk yang bisa dikoreksi.
class ReviewItemsScreen extends StatelessWidget {
  const ReviewItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = SplitBillController.instance;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final items = c.items;
        return AppScaffold(
          header: const BackHeader(title: 'Periksa item', step: 2),
          bottom: FixedActions(
            children: [
              AppButton(
                label: 'Data sudah benar',
                onPressed: items.isEmpty
                    ? null
                    : () => Navigator.of(context).pushNamed(Routes.pickFriends),
              ),
            ],
          ),
          children: [
            const InfoBanner(
                'Struk sudah dibaca. Periksa item dan harga sebelum lanjut. Ketuk item untuk mengubah.'),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: gapped([
                  for (var i = 0; i < items.length; i++)
                    _ReceiptItemRow(
                      item: items[i],
                      showDivider: i < items.length - 1,
                    ),
                  DashedAddButton(
                    label: 'Tambah item',
                    onPressed: () => showItemEditor(context),
                  ),
                ], 12),
              ),
            ),
            BillTotalsCard(controller: c),
          ],
        );
      },
    );
  }
}

class _ReceiptItemRow extends StatelessWidget {
  const _ReceiptItemRow({required this.item, required this.showDivider});

  final BillItem item;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => showItemEditor(context, item: item),
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 57),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(item.name, style: AppText.semiBold(14)),
                      const SizedBox(height: 3),
                      Text('${item.qty} x ${rupiah(item.unitPrice)}',
                          style: AppText.caption),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(rupiah(item.total), style: AppText.semiBold(14)),
                const SizedBox(width: 12),
                const Icon(AppIcons.pencil,
                    size: 15, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
        if (showDivider) ...[
          const SizedBox(height: 10),
          const AppDivider(),
        ],
      ],
    );
  }
}
