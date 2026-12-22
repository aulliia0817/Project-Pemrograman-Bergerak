import 'package:flutter/material.dart';

import '../../data/format.dart';
import '../../routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/widgets.dart';
import 'split_bill_controller.dart';
import 'split_bill_widgets.dart';

/// 11 Input manual — tagihan tanpa struk: baris nama / jumlah / harga satuan.
class ManualInputScreen extends StatefulWidget {
  const ManualInputScreen({super.key});

  @override
  State<ManualInputScreen> createState() => _ManualInputScreenState();
}

class _RowControllers {
  _RowControllers({String name = '', String qty = '1', String price = ''})
      : name = TextEditingController(text: name),
        qty = TextEditingController(text: qty),
        price = TextEditingController(text: price);

  final TextEditingController name;
  final TextEditingController qty;
  final TextEditingController price;

  int get qtyValue => parseRupiah(qty.text);
  int get priceValue => parseRupiah(price.text);
  int get total => qtyValue * priceValue;
  bool get isValid =>
      name.text.trim().isNotEmpty && qtyValue > 0 && priceValue > 0;

  void dispose() {
    name.dispose();
    qty.dispose();
    price.dispose();
  }
}

class _ManualInputScreenState extends State<ManualInputScreen> {
  final _title = TextEditingController(text: 'Ngopi sore');
  final _tax = TextEditingController();
  final List<_RowControllers> _rows = [
    _RowControllers(name: 'Kopi susu', qty: '1', price: '22.000'),
    _RowControllers(name: 'Roti bakar', qty: '2', price: '18.000'),
    _RowControllers(),
  ];

  @override
  void dispose() {
    _title.dispose();
    _tax.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  int get _subtotal => _rows.fold(0, (sum, r) => sum + r.total);
  int get _taxValue => parseRupiah(_tax.text);
  int get _total => _subtotal + _taxValue;

  void _addRow() => setState(() => _rows.add(_RowControllers()));

  void _removeRow(int index) {
    if (_rows.length <= 1) return;
    setState(() => _rows.removeAt(index).dispose());
  }

  void _continue() {
    final valid = _rows.where((r) => r.isValid).toList();
    if (valid.isEmpty) {
      showInfo(context, 'Tambahkan minimal satu item dengan harga.');
      return;
    }
    final title = _title.text.trim();
    SplitBillController.instance.startManualBill(
      title: title.isEmpty ? 'Tagihan baru' : title,
      items: [
        for (final r in valid)
          BillItem(
            name: r.name.text.trim(),
            qty: r.qtyValue,
            unitPrice: r.priceValue,
          ),
      ],
      extraFee: _taxValue,
    );
    Navigator.of(context).pushNamed(Routes.pickFriends);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      header: const BackHeader(title: 'Input manual', step: 1),
      bottom: FixedActions(
        children: [
          AppButton(label: 'Lanjut pilih teman', onPressed: _continue),
        ],
      ),
      children: [
        AppInputField(
          label: 'Nama tagihan',
          controller: _title,
          hint: 'Mis. Makan malam',
        ),
        AppCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: gapped([
              Row(
                children: [
                  Expanded(child: Text('Item', style: AppText.semiBold(12))),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 44,
                    child: Text('Jumlah',
                        textAlign: TextAlign.center,
                        style: AppText.semiBold(11)),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 92,
                    child: Text('Harga satuan',
                        textAlign: TextAlign.center,
                        style: AppText.semiBold(11)),
                  ),
                ],
              ),
              for (var i = 0; i < _rows.length; i++)
                _EditableItemRow(
                  key: ObjectKey(_rows[i]),
                  row: _rows[i],
                  onChanged: () => setState(() {}),
                  onRemove: _rows.length > 1 ? () => _removeRow(i) : null,
                ),
              DashedAddButton(label: 'Tambah item', onPressed: _addRow),
            ], 12),
          ),
        ),
        AppInputField(
          label: 'Pajak atau biaya lain (opsional)',
          controller: _tax,
          hint: 'Rp0',
          keyboardType: TextInputType.number,
          onChanged: (_) => setState(() {}),
        ),
        AppCard(
          child: FinancialRow(
            label: 'Total',
            amount: rupiah(_total),
            emphasized: true,
          ),
        ),
      ],
    );
  }
}

class _EditableItemRow extends StatelessWidget {
  const _EditableItemRow({
    super.key,
    required this.row,
    required this.onChanged,
    this.onRemove,
  });

  final _RowControllers row;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Tekan lama untuk menghapus baris (tidak ada tombol hapus di Figma).
      onLongPress: onRemove,
      child: Row(
        children: [
          Expanded(
            child: _CellField(
              controller: row.name,
              hint: 'Nama item',
              onChanged: onChanged,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 44,
            child: _CellField(
              controller: row.qty,
              hint: '1',
              numeric: true,
              textAlign: TextAlign.center,
              padding: EdgeInsets.zero,
              onChanged: onChanged,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 92,
            child: _CellField(
              controller: row.price,
              hint: '0',
              numeric: true,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

/// Kotak input kecil 52px, radius 8, teks 12 (AppTextBox memakai radius 12).
class _CellField extends StatelessWidget {
  const _CellField({
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.numeric = false,
    this.textAlign = TextAlign.start,
    this.padding = const EdgeInsets.symmetric(horizontal: 10),
  });

  final TextEditingController controller;
  final String hint;
  final VoidCallback onChanged;
  final bool numeric;
  final TextAlign textAlign;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: c),
        );
    return SizedBox(
      height: 52,
      child: TextField(
        controller: controller,
        keyboardType: numeric ? TextInputType.number : TextInputType.text,
        textAlign: textAlign,
        textAlignVertical: TextAlignVertical.center,
        onChanged: (_) => onChanged(),
        style: AppText.regular(12),
        cursorColor: AppColors.brandPrimary,
        decoration: InputDecoration(
          isDense: true,
          hintText: hint,
          hintStyle: AppText.regular(12, color: AppColors.textSecondary),
          filled: true,
          fillColor: AppColors.white,
          contentPadding: padding,
          enabledBorder: border(AppColors.border),
          focusedBorder: border(AppColors.brandPrimary),
          border: border(AppColors.border),
        ),
      ),
    );
  }
}
