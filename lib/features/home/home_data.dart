import 'package:flutter/foundation.dart';

import '../../routes.dart';
import '../budgeting/trip_controller.dart';
import '../split_bill/split_bill_controller.dart';

/// Jenis entri riwayat.
enum HistoryKind { bill, trip }

/// Satu entri di daftar riwayat, dibangun dari data tersimpan.
class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.title,
    required this.kind,
    required this.sortDate,
    required this.date,
    required this.status,
    required this.amount,
    this.finished = false,
  });

  /// Id tagihan atau perjalanan.
  final String id;
  final String title;
  final HistoryKind kind;
  final DateTime sortDate;

  /// Tanggal / rentang tanggal (tampil di layar Riwayat).
  final String date;
  final String status;
  final int amount;

  /// false = "Berjalan", true = "Selesai".
  final bool finished;

  bool get isBill => kind == HistoryKind.bill;
  String get badge => isBill ? 'Tagihan' : 'Perjalanan';

  /// Membuka entri: jadikan tagihan/perjalanan aktif, lalu kembalikan route.
  String open() {
    if (isBill) {
      SplitBillController.instance.openBill(id);
      return Routes.paymentStatus;
    }
    final trips = TripController.instance.trips;
    for (final t in trips) {
      if (t.id == id) TripController.instance.open(t);
    }
    return Routes.tripDetail;
  }
}

class HomeData {
  HomeData._();

  /// Berubah saat tagihan atau perjalanan berubah.
  static Listenable get listenable => Listenable.merge(
      [SplitBillController.instance, TripController.instance]);

  /// Semua tagihan + perjalanan, terbaru di atas.
  static List<HistoryEntry> history() {
    final bills = [
      for (final b in SplitBillController.instance.billSummaries)
        HistoryEntry(
          id: b.id,
          title: b.title,
          kind: HistoryKind.bill,
          sortDate: b.createdAt,
          date: shortDate(b.createdAt),
          status: b.finished
              ? 'Semua teman sudah bayar'
              : '${b.paidCount} dari ${b.friendCount} teman sudah bayar',
          amount: b.total,
          finished: b.finished,
        ),
    ];
    final trips = [
      for (final t in TripController.instance.trips)
        HistoryEntry(
          id: t.id,
          title: t.name,
          kind: HistoryKind.trip,
          sortDate: t.start,
          date: dateRange(t.start, t.end),
          status: t.completed ? 'Dana dikembalikan' : 'Sisa kas bersama',
          amount: t.completed ? t.totalReturned : t.remainingCash,
          finished: t.completed,
        ),
    ];
    return [...bills, ...trips]
      ..sort((a, b) => b.sortDate.compareTo(a.sortDate));
  }

  /// "Riwayat terbaru" di Beranda: satu tagihan dan satu perjalanan terbaru
  /// (urut terbaru), maksimal dua.
  static List<HistoryEntry> recent() {
    final all = history();
    final bill = all.where((e) => e.isBill).take(1);
    final trip = all.where((e) => !e.isBill).take(1);
    return [...bill, ...trip]..sort((a, b) => b.sortDate.compareTo(a.sortDate));
  }
}
