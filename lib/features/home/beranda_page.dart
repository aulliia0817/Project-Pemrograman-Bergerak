import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_text.dart';
import '../../widgets/widgets.dart';
import 'history_entry_card.dart';
import 'home_data.dart';

/// Figma "01 Beranda" (20:695). Tanpa bottom nav: dipasang oleh HomeShell.
class BerandaPage extends StatelessWidget {
  const BerandaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Hero hijau tua berada di bawah status bar -> ikon status bar putih.
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: ColoredBox(
        color: AppColors.white,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _BrandHero(),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: gapped([
                    const SectionHeading('Mau patungan apa?'),
                    ModeChoiceCard(
                      icon: AppIcons.receiptText,
                      eyebrow: 'SPLIT BILL',
                      title: 'Tagihan sekali bayar',
                      description: 'Bagi satu tagihan, misalnya makan bareng.',
                      highlighted: true,
                      onTap: () =>
                          Navigator.of(context).pushNamed(Routes.splitBill),
                    ),
                    ModeChoiceCard(
                      icon: AppIcons.wallet,
                      eyebrow: 'SPLIT BUDGETING',
                      title: 'Perjalanan',
                      description: 'Atur uang bersama selama perjalanan.',
                      onTap: () =>
                          Navigator.of(context).pushNamed(Routes.trips),
                    ),
                    SectionHeading(
                      'Riwayat terbaru',
                      action: 'Lihat semua',
                      onAction: () => homeTab.value = 1,
                    ),
                    ListenableBuilder(
                      listenable: HomeData.listenable,
                      builder: (context, _) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: gapped([
                          for (final entry in HomeData.recent())
                            HistoryEntryCard(entry: entry, showDate: false),
                        ], 13),
                      ),
                    ),
                  ], 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Brand hero": latar brand/deep, meluas ke bawah status bar.
class _BrandHero extends StatelessWidget {
  const _BrandHero();

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Container(
      color: AppColors.brandDeep,
      padding: EdgeInsets.fromLTRB(24, topInset + 20, 24, 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: gapped([
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(AppIcons.split,
                    size: 18, color: AppColors.brandPrimary),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text('SplitMate',
                    style: AppText.bold(16, color: AppColors.white)),
              ),
              const SizedBox(width: 8),
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                ),
                // Figma memakai teks putih di atas lingkaran putih (tak
                // terbaca); di sini pakai brand/deep agar inisial terlihat.
                child: Text('K',
                    style: AppText.label(12, FontWeight.w600,
                        color: AppColors.brandDeep)),
              ),
            ],
          ),
          Text('Bagi tagihan.\nTetap akrab.', style: AppText.heroTitle),
          Text(
            'Dari struk jadi patungan yang jelas. Semua tahu bagiannya, semua tenang.',
            style: AppText.regular(13, color: AppColors.heroBody),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(AppIcons.heartHandshake,
                  size: 16, color: AppColors.heroCaption),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Lebih sedikit hitung-hitungan. Lebih banyak kebersamaan.',
                  style: AppText.regular(10, color: AppColors.heroCaption),
                ),
              ),
            ],
          ),
        ], 16),
      ),
    );
  }
}
