import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../../data/format.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_text.dart';
import '../../widgets/widgets.dart';
import 'split_bill_controller.dart';

/// Garis tepi putus-putus (Figma: border dashed).
class DashedRRectPainter extends CustomPainter {
  DashedRRectPainter({
    required this.color,
    required this.radius,
    this.strokeWidth = 1,
    this.dash = 6,
    this.gap = 4,
  });

  final Color color;
  final double radius;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = strokeWidth / 2;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
          inset, inset, size.width - strokeWidth, size.height - strokeWidth),
      Radius.circular(radius),
    );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final path = Path()..addRRect(rrect);
    for (final PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + dash), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant DashedRRectPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.strokeWidth != strokeWidth;
}

/// "SplitMate/Button/04": tombol putih bertepi putus-putus brand + ikon plus
/// (mis. "Tambah item", "Tambah teman baru"). Tidak ada di widgets.dart.
class DashedAddButton extends StatelessWidget {
  const DashedAddButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: DashedRRectPainter(color: AppColors.brandPrimary, radius: 12),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            height: 48,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(AppIcons.plus,
                    size: 19, color: AppColors.brandPrimary),
                const SizedBox(width: 8),
                Text(label,
                    style: AppText.label(14, FontWeight.w600,
                        color: AppColors.brandPrimary)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Baris "Financial detail" dengan nominal 13/Medium (Figma layar 05 & 08).
/// FinancialRow bersama memakai 13/SemiBold untuk nominal.
class BillAmountRow extends StatelessWidget {
  const BillAmountRow({super.key, required this.label, required this.amount});

  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label,
              style: AppText.regular(13, color: AppColors.textSecondary)),
        ),
        const SizedBox(width: 8),
        Text(amount, style: AppText.medium(13)),
      ],
    );
  }
}

/// Kartu total: Subtotal, Pajak, garis, Total.
class BillTotalsCard extends StatelessWidget {
  const BillTotalsCard({super.key, required this.controller});

  final SplitBillController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: gapped([
          BillAmountRow(label: 'Subtotal', amount: rupiah(c.subtotal)),
          BillAmountRow(
              label: 'Pajak ${c.taxPercentLabel}%', amount: rupiah(c.tax)),
          const AppDivider(),
          FinancialRow(
              label: 'Total', amount: rupiah(c.total), emphasized: true),
        ], 12),
      ),
    );
  }
}

/// Bottom sheet untuk menambah / mengubah item. [item] null = item baru.
Future<void> showItemEditor(BuildContext context, {BillItem? item}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _ItemEditorSheet(item: item),
  );
}

class _ItemEditorSheet extends StatefulWidget {
  const _ItemEditorSheet({this.item});

  final BillItem? item;

  @override
  State<_ItemEditorSheet> createState() => _ItemEditorSheetState();
}

class _ItemEditorSheetState extends State<_ItemEditorSheet> {
  late final TextEditingController _name;
  late final TextEditingController _qty;
  late final TextEditingController _price;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _name = TextEditingController(text: item?.name ?? '');
    _qty = TextEditingController(text: '${item?.qty ?? 1}');
    _price = TextEditingController(
        text: item == null ? '' : rupiah(item.unitPrice).substring(2));
  }

  @override
  void dispose() {
    _name.dispose();
    _qty.dispose();
    _price.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final qty = parseRupiah(_qty.text);
    final price = parseRupiah(_price.text);
    if (name.isEmpty || qty <= 0 || price <= 0) {
      showInfo(context, 'Isi nama, jumlah, dan harga item dengan benar.');
      return;
    }
    final c = SplitBillController.instance;
    final item = widget.item;
    if (item == null) {
      c.addItem(name: name, qty: qty, unitPrice: price);
    } else {
      c.updateItem(item.id, name: name, qty: qty, unitPrice: price);
    }
    Navigator.of(context).pop();
  }

  void _delete() {
    final item = widget.item;
    if (item != null) SplitBillController.instance.removeItem(item.id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.item != null;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: gapped([
              Text(editing ? 'Ubah item' : 'Tambah item',
                  style: AppText.screenTitle),
              AppInputField(
                label: 'Nama item',
                controller: _name,
                hint: 'Mis. Nasi goreng',
              ),
              Row(
                children: [
                  SizedBox(
                    width: 96,
                    child: AppInputField(
                      label: 'Jumlah',
                      controller: _qty,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppInputField(
                      label: 'Harga satuan (Rp)',
                      controller: _price,
                      hint: '25.000',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              AppButton(label: 'Simpan', onPressed: _save),
              if (editing)
                AppButton.secondary(
                  label: 'Hapus item',
                  icon: AppIcons.trash,
                  onPressed: _delete,
                ),
            ], 14),
          ),
        ),
      ),
    );
  }
}
