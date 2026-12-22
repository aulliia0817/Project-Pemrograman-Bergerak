import 'package:flutter/material.dart';

import '../../data/format.dart';
import '../../routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_text.dart';
import '../../widgets/widgets.dart';
import 'trip_controller.dart';

/// 15 Konsumsi (detail satu kategori). Kategori dikirim lewat
/// `arguments` route ([TripCategory]); default Konsumsi.
class CategoryDetailScreen extends StatelessWidget {
  const CategoryDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final arg = ModalRoute.of(context)?.settings.arguments;
    final category = arg is TripCategory ? arg : TripCategory.konsumsi;
    final c = TripController.instance;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final trip = c.current;
        final items = trip.expensesIn(category);
        return AppScaffold(
          header: BackHeader(title: category.label, description: trip.name),
          bottom: FixedActions(children: [
            AppButton(
              label: 'Tambah item di ${category.label}',
              icon: AppIcons.plus,
              onPressed: () => Navigator.of(context)
                  .pushNamed(Routes.addExpense, arguments: category),
            ),
          ]),
          children: [
            AppCard(
              borderColor: AppColors.brandPrimary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: gapped([
                  Text('Total kategori',
                      style:
                          AppText.regular(13, color: AppColors.brandPrimary)),
                  Text(rupiah(trip.totalIn(category)), style: AppText.bold(32)),
                  Text(
                      items.isEmpty ? 'Belum ada item' : '${items.length} item',
                      style: AppText.caption),
                ], 12),
              ),
            ),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'Belum ada item di kategori ini.',
                  textAlign: TextAlign.center,
                  style: AppText.body,
                ),
              ),
            for (final e in items)
              _ExpenseItemCard(
                expense: e,
                description: c.describe(e),
                onEdit: () => Navigator.of(context)
                    .pushNamed(Routes.addExpense, arguments: e.id),
                onDelete: () => _confirmDelete(context, e),
              ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, TripExpense e) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        surfaceTintColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Hapus item?', style: AppText.sectionTitle),
        content: Text('"${e.name}" sebesar ${rupiah(e.amount)} akan dihapus.',
            style: AppText.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Batal',
                style: AppText.semiBold(14, color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Hapus',
                style: AppText.semiBold(14, color: AppColors.dangerText)),
          ),
        ],
      ),
    );
    if (ok == true) TripController.instance.removeExpense(e.id);
  }
}

/// "Expense item card".
class _ExpenseItemCard extends StatelessWidget {
  const _ExpenseItemCard({
    required this.expense,
    required this.description,
    required this.onEdit,
    required this.onDelete,
  });

  final TripExpense expense;
  final String description;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: gapped([
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(expense.name, style: AppText.bold(16))),
              const SizedBox(width: 8),
              StatusBadge(expense.kind.label, tone: BadgeTone.neutral),
            ],
          ),
          Text(rupiah(expense.amount), style: AppText.bold(24)),
          Text(description, style: AppText.body),
          const AppDivider(),
          Row(
            children: [
              Expanded(
                child: _OutlineButton(
                  label: 'Edit',
                  icon: AppIcons.pencil,
                  borderColor: AppColors.brandPrimary,
                  onPressed: onEdit,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _OutlineButton(
                  label: 'Hapus',
                  icon: AppIcons.trash,
                  borderColor: AppColors.black,
                  onPressed: onDelete,
                ),
              ),
            ],
          ),
        ], 12),
      ),
    );
  }
}

/// Tombol garis tepi (AppButton.secondary dengan warna tepi bebas; tombol
/// Hapus di Figma bertepi hitam).
class _OutlineButton extends StatelessWidget {
  const _OutlineButton({
    required this.label,
    required this.icon,
    required this.borderColor,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color borderColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 19, color: AppColors.brandPrimary),
              const SizedBox(width: 8),
              Text(label,
                  style: AppText.label(14, FontWeight.w600,
                      color: AppColors.brandPrimary)),
            ],
          ),
        ),
      ),
    );
  }
}
