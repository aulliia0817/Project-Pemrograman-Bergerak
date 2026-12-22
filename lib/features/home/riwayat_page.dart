import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/widgets.dart';
import 'history_entry_card.dart';
import 'home_data.dart';

/// Figma "02 Riwayat gabungan" (20:1411) dan "10 Riwayat tagihan" (20:1486).
///
/// [billsOnly] = false: tab Riwayat (tagihan + perjalanan).
/// [billsOnly] = true : Riwayat tagihan (hanya Split Bill + info banner).
/// Segmented control "Berjalan / Selesai" memfilter status entri.
/// Tanpa bottom nav: dipasang oleh HomeShell / [BillHistoryScreen].
class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key, this.billsOnly = false});

  final bool billsOnly;

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  int _segment = 0; // 0 = Berjalan, 1 = Selesai

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: HomeData.listenable,
        builder: (context, _) => _content(context),
      );

  Widget _content(BuildContext context) {
    final finished = _segment == 1;
    final entries = HomeData.history()
        .where((e) => !widget.billsOnly || e.isBill)
        .where((e) => e.finished == finished)
        .toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: ColoredBox(
        color: AppColors.white,
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: gapped([
                Text(widget.billsOnly ? 'Riwayat tagihan' : 'Riwayat',
                    style: AppText.bold(26)),
                Text(
                  widget.billsOnly
                      ? 'Split Bill'
                      : 'Tagihan dan perjalanan kamu, dalam satu daftar.',
                  style: AppText.regular(14, color: AppColors.textSecondary),
                ),
                SegmentedControl(
                  options: const ['Berjalan', 'Selesai'],
                  selectedIndex: _segment,
                  onChanged: (i) => setState(() => _segment = i),
                ),
                if (entries.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      finished
                          ? 'Belum ada yang selesai.'
                          : 'Belum ada yang berjalan.',
                      textAlign: TextAlign.center,
                      style: AppText.body,
                    ),
                  ),
                for (final entry in entries) HistoryEntryCard(entry: entry),
                if (widget.billsOnly)
                  const InfoBanner(
                      'Status diperbarui saat kamu menandai pembayaran.'),
              ], 18),
            ),
          ),
        ),
      ),
    );
  }
}

/// Route [Routes.billHistory]: Riwayat tagihan berdiri sendiri + bottom nav.
class BillHistoryScreen extends StatelessWidget {
  const BillHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.white,
      body: RiwayatPage(billsOnly: true),
      // onTap default: kembali ke root lalu pindah tab.
      bottomNavigationBar: AppBottomNav(currentIndex: 1),
    );
  }
}
