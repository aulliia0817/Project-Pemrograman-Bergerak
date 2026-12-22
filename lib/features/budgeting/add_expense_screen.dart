import 'package:flutter/material.dart';

import '../../data/format.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_text.dart';
import '../../widgets/widgets.dart';
import 'trip_controller.dart';

/// 16a/16b/16c Catat item. Satu form; isi form berubah sesuai chip
/// "Jenis transaksi" (Pengeluaran / Pemasukan / Pengembalian dana).
///
/// `arguments`: [TripCategory] (kategori awal) atau `String` id item (edit).
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _name = TextEditingController();
  final _amount = TextEditingController();

  TxKind _kind = TxKind.expense;
  TripCategory _category = TripCategory.konsumsi;

  /// null = kas bersama.
  String? _payerId;
  final Set<String> _people = {};

  String? _editingId;
  bool _initialized = false;

  TripController get _c => TripController.instance;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final trip = _c.current;
    _people.addAll(trip.participants.map((p) => p.id));
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is TripCategory) {
      _category = arg;
    } else if (arg is String) {
      final e = _c.expenseById(arg);
      if (e != null) {
        _editingId = e.id;
        _kind = e.kind;
        _category = e.category;
        _name.text = e.kind == TxKind.expense ? e.name : '';
        _amount.text = e.amount.toString();
        _payerId = e.paidById;
        _people
          ..clear()
          ..addAll(e.people);
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickCategory() async {
    final picked = await showModalBottomSheet<TripCategory>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text('Pilih kategori', style: AppText.sectionTitle),
            ),
            for (final cat in TripCategory.values)
              ListTile(
                leading: Icon(cat.icon, color: AppColors.brandPrimary),
                title: Text(cat.label, style: AppText.regular(14)),
                trailing: cat == _category
                    ? const Icon(AppIcons.check, color: AppColors.brandPrimary)
                    : null,
                onTap: () => Navigator.of(ctx).pop(cat),
              ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) setState(() => _category = picked);
  }

  void _togglePerson(String id) {
    setState(() {
      if (!_people.remove(id)) _people.add(id);
    });
  }

  void _save() {
    final amount = parseRupiah(_amount.text);
    final name = _name.text.trim();
    if (_kind == TxKind.expense && name.isEmpty) {
      showInfo(context, 'Isi nama item dulu.');
      return;
    }
    if (amount <= 0) {
      showInfo(context, 'Jumlah harus lebih dari Rp0.');
      return;
    }
    if (_people.isEmpty) {
      showInfo(context, 'Pilih minimal satu orang.');
      return;
    }
    final trip = _c.current;
    // Simpan urutan peserta sesuai daftar perjalanan.
    final people = [
      for (final p in trip.participants)
        if (_people.contains(p.id)) p.id,
    ];
    _c.saveExpense(TripExpense(
      id: _editingId,
      kind: _kind,
      category: _category,
      name: switch (_kind) {
        TxKind.expense => name,
        TxKind.income => 'Setoran kas',
        TxKind.refund => 'Pengembalian dana',
      },
      amount: amount,
      paidById: _kind == TxKind.expense ? _payerId : null,
      people: people,
    ));
    showInfo(context, '${_kind.label} ${rupiah(amount)} tersimpan.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final trip = _c.current;
    final participants = trip.participants;

    Widget peopleChips() => ChipWrap(children: [
          for (final p in participants)
            AppChoiceChip(
              label: p.name,
              selected: _people.contains(p.id),
              onTap: () => _togglePerson(p.id),
            ),
        ]);

    final amountField = AppInputField(
      label: 'Jumlah (Rp)',
      controller: _amount,
      hint: '0',
      keyboardType: TextInputType.number,
    );

    return AppScaffold(
      header: BackHeader(title: 'Catat item', description: trip.name),
      bottom: FixedActions(children: [
        Row(
          children: [
            Expanded(
              child: AppButton.secondary(
                label: 'Batal',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: AppButton(label: 'Simpan', onPressed: _save)),
          ],
        ),
      ]),
      children: [
        const SectionHeading('Jenis transaksi'),
        ChipWrap(children: [
          for (final k in TxKind.values)
            AppChoiceChip(
              label: k.label,
              selected: _kind == k,
              onTap: () => setState(() => _kind = k),
            ),
        ]),
        InfoBanner(switch (_kind) {
          TxKind.expense =>
            'Dibagi rata ke peserta yang dipilih. Kalau dibayar dari kas, '
                'kas bersama berkurang. Kalau ditalangi seseorang, otomatis '
                'diperhitungkan di saldo.',
          TxKind.income => 'Setoran dari teman yang masuk ke kas bersama.',
          TxKind.refund =>
            'Biasanya dihitung otomatis di Akhiri perjalanan. Isi di sini '
                'hanya untuk pengembalian di tengah perjalanan.',
        }),
        // 16a: Pengeluaran
        if (_kind == TxKind.expense) ...[
          AppInputField(
            label: 'Kategori',
            value: _category.label,
            onTap: _pickCategory,
          ),
          AppInputField(
            label: 'Nama item',
            controller: _name,
            hint: 'Contoh: Makan siang',
          ),
          amountField,
          const SectionHeading('Dibayar oleh'),
          ChipWrap(children: [
            AppChoiceChip(
              label: 'Kas bersama',
              selected: _payerId == null,
              onTap: () => setState(() => _payerId = null),
            ),
            for (final p in participants)
              AppChoiceChip(
                label: p.name,
                selected: _payerId == p.id,
                onTap: () => setState(() => _payerId = p.id),
              ),
          ]),
          const SectionHeading('Pembagian'),
          Text('Ditanggung oleh', style: AppText.body),
          peopleChips(),
        ],
        // 16b: Pemasukan
        if (_kind == TxKind.income) ...[
          amountField,
          const SectionHeading('Setoran dari'),
          peopleChips(),
        ],
        // 16c: Pengembalian dana
        if (_kind == TxKind.refund) ...[
          amountField,
          const SectionHeading('Dikembalikan ke'),
          peopleChips(),
        ],
      ],
    );
  }
}
