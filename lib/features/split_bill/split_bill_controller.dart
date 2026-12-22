import 'package:flutter/foundation.dart';

import '../../data/local_db.dart';
import '../../data/people.dart';

/// Satu baris item di tagihan.
class BillItem {
  BillItem({
    String? id,
    required this.name,
    required this.qty,
    required this.unitPrice,
  }) : id = id ?? _nextId();

  final String id;
  final String name;
  final int qty;
  final int unitPrice;

  int get total => qty * unitPrice;

  BillItem copyWith({String? name, int? qty, int? unitPrice}) => BillItem(
        id: id,
        name: name ?? this.name,
        qty: qty ?? this.qty,
        unitPrice: unitPrice ?? this.unitPrice,
      );

  static int _counter = 0;
  static String _nextId() =>
      'item_${DateTime.now().microsecondsSinceEpoch}_${_counter++}';
}

/// Ringkasan satu tagihan untuk daftar riwayat.
class BillSummary {
  const BillSummary({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.total,
    required this.friendCount,
    required this.paidCount,
    required this.people,
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final int total;
  final int friendCount;
  final int paidCount;
  final List<Person> people;

  bool get finished => friendCount > 0 && paidCount >= friendCount;
}

/// State alur Split Bill (03–09, 11). Singleton, dipakai lewat
/// `ListenableBuilder(listenable: SplitBillController.instance, ...)`.
class SplitBillController extends ChangeNotifier {
  SplitBillController._() {
    _seedSample();
    _billId = 'sample_makan_malam';
    _createdAt = DateTime(2026, 11, 6);
    _archive();
  }

  static final SplitBillController instance = SplitBillController._();

  // -------------------------------------------------------------------------
  // Penyimpanan lokal (SQLite)
  // -------------------------------------------------------------------------

  static const _dbKey = 'split_bill';

  Map<String, dynamic> _stateJson() => {
        'billId': _billId,
        'createdAt': _createdAt.toIso8601String(),
        'title': _title,
        'items': [
          for (final i in _items)
            {'id': i.id, 'name': i.name, 'qty': i.qty, 'unitPrice': i.unitPrice}
        ],
        'participants': [for (final p in _participants) personToJson(p)],
        'payerId': _payerId,
        'assignments': {
          for (final e in _assignments.entries) e.key: e.value.toList()
        },
        'equalSplit': _equalSplit,
        'taxRate': _taxRate,
        'fixedFee': _fixedFee,
        'paid': _paid.toList(),
      };

  /// Seluruh isi database: tagihan aktif + arsip riwayat.
  Map<String, dynamic> toJson() => {
        'current': _stateJson(),
        'history': _history,
      };

  String _billId = 'bill_init';
  DateTime _createdAt = DateTime.now();

  /// Arsip semua tagihan (terbaru di depan). Tiap entri berisi ringkasan
  /// untuk daftar riwayat + `data` (state lengkap untuk dibuka kembali).
  final List<Map<String, dynamic>> _history = [];

  /// Ringkasan tagihan untuk layar Riwayat/Beranda.
  List<BillSummary> get billSummaries => [
        for (final h in _history)
          BillSummary(
            id: h['id'] as String,
            title: h['title'] as String,
            createdAt: DateTime.parse(h['createdAt'] as String),
            total: h['total'] as int,
            friendCount: h['friendCount'] as int,
            paidCount: h['paidCount'] as int,
            people: [
              for (final p in h['people'] as List)
                personFromJson(p as Map<String, dynamic>)
            ],
          )
      ];

  /// Simpan tagihan aktif ke arsip begitu sudah punya teman yang ikut patungan.
  void _archive() {
    if (friends.isEmpty || _items.isEmpty) return;
    final entry = <String, dynamic>{
      'id': _billId,
      'createdAt': _createdAt.toIso8601String(),
      'title': _title.isEmpty ? 'Tagihan' : _title,
      'total': total,
      'friendCount': friendCount,
      'paidCount': paidFriendCount,
      'people': [for (final p in _participants) personToJson(p)],
      'data': _stateJson(),
    };
    final i = _history.indexWhere((h) => h['id'] == _billId);
    if (i >= 0) {
      _history[i] = entry;
    } else {
      _history.insert(0, entry);
    }
  }

  /// Buka tagihan dari riwayat sebagai tagihan aktif.
  bool openBill(String id) {
    for (final h in _history) {
      if (h['id'] == id) {
        if (_applyState(h['data'] as Map<String, dynamic>)) {
          notifyListeners();
          return true;
        }
      }
    }
    return false;
  }

  /// Hapus tagihan dari riwayat.
  void deleteBill(String id) {
    _history.removeWhere((h) => h['id'] == id);
    notifyListeners();
  }

  /// Muat data tersimpan; jika belum ada, data contoh tetap dipakai.
  Future<void> restore() async {
    final j = await LocalDb.read(_dbKey);
    if (j == null) return;
    final current = (j['current'] as Map<String, dynamic>?) ?? j;
    if (!_applyState(current)) return;
    final hist = j['history'];
    if (hist is List) {
      _history
        ..clear()
        ..addAll([for (final h in hist) Map<String, dynamic>.from(h as Map)]);
    }
    _archive();
    super.notifyListeners();
  }

  bool _applyState(Map<String, dynamic> j) {
    try {
      final items = [
        for (final e in j['items'] as List)
          BillItem(
            id: (e as Map)['id'] as String,
            name: e['name'] as String,
            qty: e['qty'] as int,
            unitPrice: e['unitPrice'] as int,
          )
      ];
      final people = [
        for (final e in j['participants'] as List)
          personFromJson(e as Map<String, dynamic>)
      ];
      _billId = (j['billId'] as String?) ?? 'bill_${DateTime.now().microsecondsSinceEpoch}';
      _createdAt = DateTime.tryParse((j['createdAt'] as String?) ?? '') ??
          DateTime.now();
      _title = j['title'] as String;
      _items
        ..clear()
        ..addAll(items);
      _participants
        ..clear()
        ..addAll(people);
      _payerId = j['payerId'] as String?;
      _assignments
        ..clear()
        ..addAll({
          for (final e in (j['assignments'] as Map).entries)
            e.key as String: {for (final x in e.value as List) x as String}
        });
      _equalSplit = j['equalSplit'] as bool;
      _taxRate = (j['taxRate'] as num).toDouble();
      _fixedFee = j['fixedFee'] as int?;
      _paid
        ..clear()
        ..addAll([for (final x in j['paid'] as List) x as String]);
      return true;
    } catch (e) {
      debugPrint('SplitBillController: gagal memuat state: $e');
      return false;
    }
  }

  @override
  void notifyListeners() {
    _archive();
    super.notifyListeners();
    LocalDb.save(_dbKey, toJson);
  }

  String _title = '';
  final List<BillItem> _items = [];
  final List<Person> _participants = [];
  String? _payerId;
  final Map<String, Set<String>> _assignments = {};
  bool _equalSplit = false;

  /// Pajak dalam persen (0.10 = 10%). Dipakai jika [_fixedFee] null.
  double _taxRate = 0;

  /// Pajak/biaya tetap dari input manual.
  int? _fixedFee;
  final Set<String> _paid = {};

  // -------------------------------------------------------------------------
  // Data contoh (Figma 08/09: "Makan malam", Rp139.700, dibayar Rina)
  // -------------------------------------------------------------------------

  static List<BillItem> _sampleItems() => [
        BillItem(name: 'Nasi goreng spesial', qty: 2, unitPrice: 25000),
        BillItem(name: 'Mie ayam', qty: 1, unitPrice: 25000),
        BillItem(name: 'Sate ayam', qty: 1, unitPrice: 30000),
        BillItem(name: 'Es jeruk', qty: 2, unitPrice: 11000),
      ];

  void _seedSample() {
    _reset(title: 'Makan malam', items: _sampleItems(), taxRate: 0.10);
    _participants
      ..clear()
      ..addAll(const [People.kamu, People.rina, People.dimas, People.sari]);
    _payerId = People.rina.id;
    // Kamu & Rina: nasi goreng + es jeruk, Dimas: mie ayam, Sari: sate ayam.
    _assignments[_items[0].id] = {People.kamu.id, People.rina.id};
    _assignments[_items[1].id] = {People.dimas.id};
    _assignments[_items[2].id] = {People.sari.id};
    _assignments[_items[3].id] = {People.kamu.id, People.rina.id};
    _paid.add(People.kamu.id);
  }

  void _reset({
    required String title,
    required List<BillItem> items,
    double taxRate = 0,
    int? fixedFee,
  }) {
    _billId = 'bill_${DateTime.now().microsecondsSinceEpoch}';
    _createdAt = DateTime.now();
    _title = title;
    _items
      ..clear()
      ..addAll(items);
    _participants
      ..clear()
      ..add(People.kamu);
    _payerId = People.kamu.id;
    _assignments.clear();
    _equalSplit = false;
    _taxRate = taxRate;
    _fixedFee = fixedFee;
    _paid.clear();
  }

  // -------------------------------------------------------------------------
  // Memulai tagihan
  // -------------------------------------------------------------------------

  /// Hasil "scan" struk (disimulasikan): item contoh + pajak 10%.
  void loadSampleReceipt() {
    _reset(title: 'Makan malam', items: _sampleItems(), taxRate: 0.10);
    notifyListeners();
  }

  /// Tagihan dari layar Input manual.
  void startManualBill({
    required String title,
    required List<BillItem> items,
    int extraFee = 0,
  }) {
    _reset(title: title, items: items, fixedFee: extraFee);
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Item
  // -------------------------------------------------------------------------

  String get title => _title;
  List<BillItem> get items => List.unmodifiable(_items);

  void addItem({required String name, required int qty, required int unitPrice}) {
    final item = BillItem(name: name, qty: qty, unitPrice: unitPrice);
    _items.add(item);
    if (_equalSplit) {
      _assignments[item.id] = {for (final p in _participants) p.id};
    }
    notifyListeners();
  }

  void updateItem(String id,
      {required String name, required int qty, required int unitPrice}) {
    final i = _items.indexWhere((e) => e.id == id);
    if (i < 0) return;
    _items[i] = _items[i].copyWith(name: name, qty: qty, unitPrice: unitPrice);
    notifyListeners();
  }

  void removeItem(String id) {
    _items.removeWhere((e) => e.id == id);
    _assignments.remove(id);
    notifyListeners();
  }

  int get subtotal => _items.fold(0, (sum, e) => sum + e.total);

  int get tax => _fixedFee ?? (subtotal * _taxRate).round();

  int get total => subtotal + tax;

  /// Persentase pajak tanpa tanda %, mis. "10" atau "7,5".
  String get taxPercentLabel {
    final double pct;
    if (_fixedFee != null) {
      pct = subtotal == 0 ? 0 : _fixedFee! / subtotal * 100;
    } else {
      pct = _taxRate * 100;
    }
    final rounded = (pct * 10).round() / 10;
    if (rounded == rounded.roundToDouble()) return rounded.toInt().toString();
    return rounded.toStringAsFixed(1).replaceAll('.', ',');
  }

  /// Label pajak untuk kalimat, mis. "Pajak 10%" / "Biaya tambahan".
  String get taxLabel =>
      _fixedFee != null ? 'Biaya tambahan' : 'Pajak $taxPercentLabel%';

  // -------------------------------------------------------------------------
  // Peserta & pembayar
  // -------------------------------------------------------------------------

  List<Person> get participants => List.unmodifiable(_participants);

  void addParticipant(String name) {
    final person = People.create(name, _participants.length);
    _participants.add(person);
    if (_equalSplit) {
      for (final item in _items) {
        _assignments.putIfAbsent(item.id, () => <String>{}).add(person.id);
      }
    }
    notifyListeners();
  }

  void removeParticipant(String id) {
    if (id == People.kamu.id) return;
    _participants.removeWhere((p) => p.id == id);
    for (final set in _assignments.values) {
      set.remove(id);
    }
    _paid.remove(id);
    if (_payerId == id) {
      _payerId = _participants.isEmpty ? null : _participants.first.id;
    }
    notifyListeners();
  }

  Person? get payer {
    for (final p in _participants) {
      if (p.id == _payerId) return p;
    }
    return null;
  }

  void setPayer(String id) {
    _payerId = id;
    _paid.remove(id);
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Pembagian item
  // -------------------------------------------------------------------------

  bool get equalSplit => _equalSplit;

  void setEqualSplit(bool value) {
    _equalSplit = value;
    if (value) {
      for (final item in _items) {
        _assignments[item.id] = {for (final p in _participants) p.id};
      }
    }
    notifyListeners();
  }

  bool isAssigned(String itemId, String personId) =>
      _assignments[itemId]?.contains(personId) ?? false;

  List<Person> assigneesOf(String itemId) {
    final set = _assignments[itemId];
    if (set == null) return const [];
    return _participants.where((p) => set.contains(p.id)).toList();
  }

  void toggleAssignment(String itemId, String personId) {
    final set = _assignments.putIfAbsent(itemId, () => <String>{});
    if (!set.remove(personId)) set.add(personId);
    _equalSplit = false;
    notifyListeners();
  }

  bool get allItemsAssigned =>
      _items.isNotEmpty && _items.every((e) => assigneesOf(e.id).isNotEmpty);

  /// Bagian item (sebelum pajak) untuk satu orang.
  double itemShareOf(String personId) {
    var sum = 0.0;
    for (final item in _items) {
      final people = assigneesOf(item.id);
      if (people.any((p) => p.id == personId)) {
        sum += item.total / people.length;
      }
    }
    return sum;
  }

  /// Porsi pajak, proporsional terhadap bagian item.
  double taxShareOf(String personId) {
    final sub = subtotal;
    if (sub == 0) return 0;
    return itemShareOf(personId) / sub * tax;
  }

  double totalOf(String personId) =>
      itemShareOf(personId) + taxShareOf(personId);

  // -------------------------------------------------------------------------
  // Status pembayaran
  // -------------------------------------------------------------------------

  /// Peserta selain pembayar (yang harus membayar ke pembayar).
  List<Person> get friends =>
      _participants.where((p) => p.id != _payerId).toList();

  int get friendCount => friends.length;

  int get paidFriendCount => friends.where((p) => _paid.contains(p.id)).length;

  bool isPaid(String personId) => _paid.contains(personId);

  void setPaid(String personId, bool paid) {
    if (paid) {
      _paid.add(personId);
    } else {
      _paid.remove(personId);
    }
    notifyListeners();
  }

  /// Total yang harus dikumpulkan dari teman.
  double get owedTotal => friends.fold(0.0, (sum, p) => sum + totalOf(p.id));

  /// Total yang sudah dibayar teman.
  double get collectedTotal => friends
      .where((p) => _paid.contains(p.id))
      .fold(0.0, (sum, p) => sum + totalOf(p.id));
}
