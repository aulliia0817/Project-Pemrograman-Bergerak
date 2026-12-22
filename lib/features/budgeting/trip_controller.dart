import 'package:flutter/material.dart';

import '../../data/format.dart';
import '../../data/local_db.dart';
import '../../data/people.dart';
import '../../theme/app_icons.dart';

/// Kategori pengeluaran perjalanan (urutan sesuai Figma 14).
enum TripCategory {
  transportasi('Transportasi', AppIcons.carFront),
  akomodasi('Akomodasi', AppIcons.bedDouble),
  konsumsi('Konsumsi', AppIcons.utensils),
  wisata('Wisata & Hiburan', AppIcons.ticket),
  parkir('Parkir & Retribusi', AppIcons.squareParking),
  perlengkapan('Perlengkapan', AppIcons.backpack),
  dokumentasi('Dokumentasi', AppIcons.camera),
  belanja('Belanja & Oleh-oleh', AppIcons.shoppingBag);

  const TripCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Jenis transaksi (chip di 16a/16b/16c).
enum TxKind {
  expense('Pengeluaran'),
  income('Pemasukan'),
  refund('Pengembalian dana');

  const TxKind(this.label);

  final String label;
}

/// Satu transaksi perjalanan: pengeluaran, setoran ke kas (pemasukan),
/// atau pengembalian dana dari kas.
class TripExpense {
  TripExpense({
    String? id,
    this.kind = TxKind.expense,
    this.category = TripCategory.konsumsi,
    required this.name,
    required this.amount,
    this.paidById,
    required this.people,
  }) : id = id ?? _nextId();

  final String id;
  final TxKind kind;

  /// Hanya bermakna untuk [TxKind.expense].
  final TripCategory category;
  final String name;
  final int amount;

  /// Pengeluaran: null = dibayar dari kas bersama; selain itu id orang
  /// yang menalangi. Diabaikan untuk jenis lain.
  final String? paidById;

  /// Pengeluaran: yang menanggung. Pemasukan: yang menyetor.
  /// Pengembalian dana: yang menerima. Nominal dibagi rata.
  final List<String> people;

  bool get isExpense => kind == TxKind.expense;
  bool get fromSharedCash => isExpense && paidById == null;

  /// Bagian satu orang (dibagi rata; sisa pembulatan ke orang pertama).
  int shareOf(String personId) {
    if (people.isEmpty || !people.contains(personId)) return 0;
    final base = amount ~/ people.length;
    final rest = amount - base * people.length;
    return people.first == personId ? base + rest : base;
  }

  static int _counter = 0;
  static String _nextId() =>
      'tx_${DateTime.now().microsecondsSinceEpoch}_${_counter++}';
}

/// Saldo satu peserta.
class PersonBalance {
  const PersonBalance({
    required this.person,
    required this.deposit,
    required this.paidPersonally,
    required this.share,
    required this.refunded,
  });

  final Person person;

  /// Setoran ke kas bersama.
  final int deposit;

  /// Total pengeluaran yang ditalangi pribadi.
  final int paidPersonally;

  /// Total bagian pengeluaran yang ditanggung.
  final int share;

  /// Pengembalian dana yang sudah diterima di tengah perjalanan.
  final int refunded;

  /// Saldo = setoran + talangan - bagian pengeluaran (- pengembalian).
  /// Positif = akan menerima, negatif = perlu menyetor.
  int get net => deposit + paidPersonally - share - refunded;
}

/// Penyelesaian satu orang di akhir perjalanan. Yang saldonya minus
/// menyetor ke kas dulu, lalu kas mengembalikan dana ke yang saldonya plus.
class Settlement {
  const Settlement({required this.balance});

  final PersonBalance balance;

  Person get person => balance.person;
  String get id => person.id;

  /// true = perlu menyetor; false = menerima pengembalian.
  bool get pays => balance.net < 0;
  int get amount => balance.net.abs();

  /// "Setoran Rp300.000, bagian Rp340.000" /
  /// "Ganti talangan Rp420.000 + sisa setoran Rp70.000".
  String get detail {
    final b = balance;
    final rest = b.deposit - b.share - b.refunded;
    if (pays) {
      final base = 'Setoran ${rupiah(b.deposit)}, bagian ${rupiah(b.share)}';
      return b.paidPersonally > 0
          ? '$base, talangan ${rupiah(b.paidPersonally)}'
          : base;
    }
    if (b.paidPersonally <= 0) return 'Sisa setoran ${rupiah(rest)}';
    final talangan = 'Ganti talangan ${rupiah(b.paidPersonally)}';
    if (rest > 0) return '$talangan + sisa setoran ${rupiah(rest)}';
    if (rest < 0) return '$talangan - kekurangan setoran ${rupiah(-rest)}';
    return talangan;
  }

  /// "Menyetor" / "Menerima".
  String get verb => pays ? 'Menyetor' : 'Menerima';

  /// "Sudah menyetor" / "Sudah dikembalikan".
  String get doneLabel => pays ? 'Sudah menyetor' : 'Sudah dikembalikan';
}

/// Satu perjalanan.
class Trip {
  Trip({
    String? id,
    required this.name,
    required this.start,
    required this.end,
    required this.participants,
    List<TripExpense>? transactions,
    this.reserve = 0,
    this.completed = false,
  })  : id = id ?? 'trip_${DateTime.now().microsecondsSinceEpoch}',
        transactions = transactions ?? [];

  final String id;
  String name;
  DateTime start;
  DateTime end;
  final List<Person> participants;
  final List<TripExpense> transactions;

  /// Uang kas yang disisihkan untuk cadangan. Masih milik peserta, jadi
  /// ikut dibagikan saat perjalanan diakhiri.
  int reserve;
  bool completed;

  /// Id settlement yang sudah ditandai beres.
  final Set<String> settledIds = {};

  Iterable<TripExpense> _of(TxKind k) =>
      transactions.where((t) => t.kind == k);

  int _sum(Iterable<TripExpense> list) =>
      list.fold(0, (a, t) => a + t.amount);

  List<TripExpense> get expenses => _of(TxKind.expense).toList();

  int get totalDeposit => _sum(_of(TxKind.income));
  int get totalRefunded => _sum(_of(TxKind.refund));
  int get totalSpent => _sum(_of(TxKind.expense));
  int get spentFromCash => _sum(expenses.where((e) => e.fromSharedCash));

  /// Isi kas sebenarnya (termasuk cadangan).
  int get cashOnHand => totalDeposit - spentFromCash - totalRefunded;

  /// Sisa kas bersama yang bisa dipakai (tanpa cadangan).
  int get remainingCash => cashOnHand - reserve;

  List<TripExpense> expensesIn(TripCategory c) =>
      expenses.where((e) => e.category == c).toList();

  int totalIn(TripCategory c) => _sum(expensesIn(c));

  Person personById(String id) {
    for (final p in participants) {
      if (p.id == id) return p;
    }
    for (final p in People.all) {
      if (p.id == id) return p;
    }
    return Person(id: id, name: id, color: People.kamu.color);
  }

  List<PersonBalance> get balances => [
        for (final p in participants)
          PersonBalance(
            person: p,
            deposit: _of(TxKind.income).fold(0, (a, t) => a + t.shareOf(p.id)),
            paidPersonally: _sum(expenses.where((e) => e.paidById == p.id)),
            share: expenses.fold(0, (a, e) => a + e.shareOf(p.id)),
            refunded:
                _of(TxKind.refund).fold(0, (a, t) => a + t.shareOf(p.id)),
          ),
      ];

  /// Rencana penyelesaian: yang perlu menyetor didahulukan, lalu yang
  /// menerima pengembalian (urut peserta). Saldo nol tidak perlu apa-apa.
  List<Settlement> get settlements {
    final list = [
      for (final b in balances)
        if (b.net != 0) Settlement(balance: b),
    ];
    return [
      ...list.where((s) => s.pays),
      ...list.where((s) => !s.pays),
    ];
  }

  /// Total dana yang dikembalikan ke peserta.
  int get totalReturned => settlements
      .where((s) => !s.pays)
      .fold(0, (a, s) => a + s.amount);

  int get settledCount =>
      settlements.where((s) => settledIds.contains(s.id)).length;

  bool get allSettled => settlements.every((s) => settledIds.contains(s.id));
}

/// State alur Split Budgeting (12–18b). Singleton, dipakai lewat
/// `ListenableBuilder(listenable: TripController.instance, ...)`.
class TripController extends ChangeNotifier {
  TripController._() {
    _seedSample();
  }

  static final TripController instance = TripController._();

  // -------------------------------------------------------------------------
  // Penyimpanan lokal (SQLite)
  // -------------------------------------------------------------------------

  static const _dbKey = 'trips';

  Map<String, dynamic> toJson() => {
        'currentId': _currentId,
        'trips': [
          for (final t in _trips)
            {
              'id': t.id,
              'name': t.name,
              'start': t.start.toIso8601String(),
              'end': t.end.toIso8601String(),
              'participants': [for (final p in t.participants) personToJson(p)],
              'reserve': t.reserve,
              'completed': t.completed,
              'settledIds': t.settledIds.toList(),
              'transactions': [
                for (final x in t.transactions)
                  {
                    'id': x.id,
                    'kind': x.kind.name,
                    'category': x.category.name,
                    'name': x.name,
                    'amount': x.amount,
                    'paidById': x.paidById,
                    'people': x.people,
                  }
              ],
            }
        ],
      };

  /// Muat data tersimpan; jika belum ada, data contoh tetap dipakai.
  Future<void> restore() async {
    final j = await LocalDb.read(_dbKey);
    if (j == null) return;
    try {
      final loaded = <Trip>[];
      for (final raw in j['trips'] as List) {
        final m = raw as Map<String, dynamic>;
        final trip = Trip(
          id: m['id'] as String,
          name: m['name'] as String,
          start: DateTime.parse(m['start'] as String),
          end: DateTime.parse(m['end'] as String),
          participants: [
            for (final p in m['participants'] as List)
              personFromJson(p as Map<String, dynamic>)
          ],
          transactions: [
            for (final x in m['transactions'] as List)
              TripExpense(
                id: (x as Map)['id'] as String,
                kind: TxKind.values.byName(x['kind'] as String),
                category: TripCategory.values.byName(x['category'] as String),
                name: x['name'] as String,
                amount: x['amount'] as int,
                paidById: x['paidById'] as String?,
                people: [for (final id in x['people'] as List) id as String],
              )
          ],
          reserve: m['reserve'] as int,
          completed: m['completed'] as bool,
        );
        trip.settledIds
            .addAll([for (final id in m['settledIds'] as List) id as String]);
        loaded.add(trip);
      }
      _trips
        ..clear()
        ..addAll(loaded);
      _currentId = j['currentId'] as String?;
      super.notifyListeners();
    } catch (e) {
      debugPrint('TripController.restore gagal: $e');
    }
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    LocalDb.save(_dbKey, toJson);
  }

  final List<Trip> _trips = [];
  String? _currentId;

  List<Trip> get trips => List.unmodifiable(_trips);
  List<Trip> get activeTrips => _trips.where((t) => !t.completed).toList();
  List<Trip> get completedTrips => _trips.where((t) => t.completed).toList();

  /// Perjalanan yang sedang dibuka (default: perjalanan aktif pertama).
  Trip get current {
    for (final t in _trips) {
      if (t.id == _currentId) return t;
    }
    final active = activeTrips;
    return active.isNotEmpty ? active.first : _trips.first;
  }

  void open(Trip trip) {
    _currentId = trip.id;
    notifyListeners();
  }

  Trip createTrip({
    required String name,
    required DateTime start,
    required DateTime end,
    required List<Person> participants,
  }) {
    final trip = Trip(
      name: name,
      start: start,
      end: end,
      participants: List.of(participants),
    );
    _trips.insert(0, trip);
    _currentId = trip.id;
    notifyListeners();
    return trip;
  }

  /// Tambah baru atau ganti (id sama) transaksi di perjalanan aktif.
  void saveExpense(TripExpense tx) {
    final list = current.transactions;
    final i = list.indexWhere((e) => e.id == tx.id);
    if (i >= 0) {
      list[i] = tx;
    } else {
      list.add(tx);
    }
    // Rencana penyelesaian berubah; tanda "sudah" lama tidak berlaku.
    current.settledIds.clear();
    notifyListeners();
  }

  void removeExpense(String id) {
    current.transactions.removeWhere((e) => e.id == id);
    current.settledIds.clear();
    notifyListeners();
  }

  TripExpense? expenseById(String id) {
    for (final e in current.transactions) {
      if (e.id == id) return e;
    }
    return null;
  }

  /// "Pengeluaran, dari kas, dibagi ke 4 orang."
  String describe(TripExpense e) {
    final t = current;
    String names() => e.people.map((id) => t.personById(id).name).join(', ');
    switch (e.kind) {
      case TxKind.expense:
        final source = e.paidById == null
            ? 'dari kas'
            : 'ditalangi ${t.personById(e.paidById!).name}';
        return 'Pengeluaran, $source, dibagi ke ${e.people.length} orang.';
      case TxKind.income:
        return 'Pemasukan, setoran dari ${names()}.';
      case TxKind.refund:
        return 'Pengembalian dana ke ${names()}.';
    }
  }

  void toggleSettled(String settlementId) {
    final s = current.settledIds;
    if (!s.remove(settlementId)) s.add(settlementId);
    notifyListeners();
  }

  void markSettled(String settlementId) {
    current.settledIds.add(settlementId);
    notifyListeners();
  }

  void completeCurrent() {
    current.completed = true;
    _currentId = null;
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Data contoh dari Figma (12, 14, 15, 17, 18a)
  // -------------------------------------------------------------------------
  void _seedSample() {
    const k = 'kamu', r = 'rina', d = 'dimas', s = 'sari';
    const all = [k, r, d, s];
    final bali = Trip(
      id: 'bali',
      name: 'Liburan Bali',
      start: DateTime(2026, 12, 12),
      end: DateTime(2026, 12, 15),
      participants: List.of(People.all),
      reserve: 200000,
      transactions: [
        // Setoran: Kamu/Rina/Dimas Rp500.000, Sari Rp300.000 = Rp1.800.000
        TripExpense(
            kind: TxKind.income,
            name: 'Setoran kas',
            amount: 1500000,
            people: const [k, r, d]),
        TripExpense(
            kind: TxKind.income,
            name: 'Setoran kas',
            amount: 300000,
            people: const [s]),
        // Pengeluaran (total Rp1.540.000; Rp1.120.000 dari kas)
        TripExpense(
            category: TripCategory.transportasi,
            name: 'Sewa mobil',
            amount: 400000,
            people: all),
        TripExpense(
            category: TripCategory.transportasi,
            name: 'Bensin',
            amount: 70000,
            people: all),
        TripExpense(
            category: TripCategory.konsumsi,
            name: 'Makan siang',
            amount: 200000,
            people: all),
        TripExpense(
            category: TripCategory.konsumsi,
            name: 'Makan malam',
            amount: 420000,
            paidById: r,
            people: all),
        TripExpense(
            category: TripCategory.wisata,
            name: 'Tiket masuk wisata',
            amount: 240000,
            people: all),
        TripExpense(
            category: TripCategory.parkir,
            name: 'Parkir & retribusi',
            amount: 30000,
            people: all),
        TripExpense(
            category: TripCategory.dokumentasi,
            name: 'Sewa kamera',
            amount: 180000,
            people: const [k, r]),
      ],
    );
    final bromo = Trip(
      id: 'bromo',
      name: 'Camping Bromo',
      start: DateTime(2026, 10, 3),
      end: DateTime(2026, 10, 4),
      participants: const [People.kamu, People.rina, People.dimas],
      transactions: [
        TripExpense(
            kind: TxKind.income,
            name: 'Setoran kas',
            amount: 900000,
            people: const [k, r, d]),
        TripExpense(
            category: TripCategory.perlengkapan,
            name: 'Sewa tenda',
            amount: 360000,
            people: const [k, r, d]),
        TripExpense(
            category: TripCategory.transportasi,
            name: 'Jeep Bromo',
            amount: 500000,
            people: const [k, r, d]),
      ],
      completed: true,
    );
    _trips.addAll([bali, bromo]);
  }
}

// ---------------------------------------------------------------------------
// Format tanggal (tanpa paket intl)
// ---------------------------------------------------------------------------

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', //
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

String shortDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// "12 sampai 15 Des 2026".
String dateRange(DateTime a, DateTime b) {
  if (a.year == b.year && a.month == b.month) {
    return '${a.day} sampai ${shortDate(b)}';
  }
  if (a.year == b.year) {
    return '${a.day} ${_months[a.month - 1]} sampai ${shortDate(b)}';
  }
  return '${shortDate(a)} sampai ${shortDate(b)}';
}

/// "12 sampai 15 Des 2026, 4 peserta".
String tripSubtitle(Trip t) =>
    '${dateRange(t.start, t.end)}, ${t.participants.length} peserta';
