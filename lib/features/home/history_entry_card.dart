import 'package:flutter/material.dart';

import '../../data/format.dart';
import '../../theme/app_colors.dart';
import '../../widgets/widgets.dart';
import 'home_data.dart';

/// [HistoryCard] untuk satu [HistoryEntry]; ketuk = buka layar terkait.
class HistoryEntryCard extends StatelessWidget {
  const HistoryEntryCard({
    super.key,
    required this.entry,
    this.showDate = true,
  });

  final HistoryEntry entry;

  /// Beranda tidak menampilkan tanggal, layar Riwayat menampilkannya.
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final pending = entry.isBill && !entry.finished;
    return HistoryCard(
      title: entry.title,
      badge: entry.badge,
      badgeTone: entry.isBill ? BadgeTone.success : BadgeTone.trip,
      description: showDate ? entry.date : null,
      status: entry.status,
      statusColor: pending ? AppColors.warningText : AppColors.textSecondary,
      amount: rupiah(entry.amount),
      onTap: () => Navigator.of(context).pushNamed(entry.open()),
    );
  }
}
