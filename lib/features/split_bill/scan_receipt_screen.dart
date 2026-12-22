import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_text.dart';
import '../../widgets/widgets.dart';
import 'receipt_scanner.dart';
import 'split_bill_controller.dart';
import 'split_bill_widgets.dart';

/// 04 Scan struk: foto/galeri -> OCR di perangkat (ML Kit) -> item struk.
class ScanReceiptScreen extends StatefulWidget {
  const ScanReceiptScreen({super.key});

  @override
  State<ScanReceiptScreen> createState() => _ScanReceiptScreenState();
}

class _ScanReceiptScreenState extends State<ScanReceiptScreen> {
  final _picker = ImagePicker();
  bool _scanning = false;

  Future<void> _scan(ImageSource source) async {
    if (_scanning) return;
    try {
      final file = await _picker.pickImage(
          source: source, imageQuality: 90, maxWidth: 2200);
      if (file == null || !mounted) return;
      setState(() => _scanning = true);
      final parsed = await ReceiptScanner().scan(file.path);
      if (!mounted) return;
      setState(() => _scanning = false);
      if (parsed.isEmpty) {
        showInfo(context,
            'Item tidak terbaca. Coba foto lebih jelas, atau pakai input manual.');
        return;
      }
      SplitBillController.instance.startManualBill(
        title: 'Tagihan',
        items: [
          for (final i in parsed.items)
            BillItem(name: i.name, qty: i.qty, unitPrice: i.unitPrice),
        ],
        extraFee: parsed.fee,
      );
      showInfo(context, '${parsed.items.length} item terbaca. Periksa dulu ya.');
      Navigator.of(context).pushNamed(Routes.reviewItems);
    } catch (e) {
      if (!mounted) return;
      setState(() => _scanning = false);
      showInfo(context, 'Gagal membaca struk. Coba lagi atau input manual.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      header: const BackHeader(title: 'Scan struk', step: 1),
      bottom: FixedActions(
        children: [
          AppButton(
            label: _scanning ? 'Membaca struk...' : 'Ambil foto',
            icon: AppIcons.camera,
            onPressed: _scanning ? null : () => _scan(ImageSource.camera),
          ),
          AppButton.secondary(
            label: 'Unggah dari galeri',
            icon: AppIcons.image,
            onPressed: _scanning ? null : () => _scan(ImageSource.gallery),
          ),
        ],
      ),
      children: [
        CustomPaint(
          painter: DashedRRectPainter(
            color: AppColors.brandPrimary,
            radius: 16,
            strokeWidth: 1.5,
          ),
          child: Container(
            height: 358,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.brandSubtle,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ReceiptPreview(scanning: _scanning),
                const SizedBox(height: 24),
                Text(
                  'Arahkan kamera ke struk. Pastikan semua baris terlihat jelas.',
                  textAlign: TextAlign.center,
                  style: AppText.semiBold(15),
                ),
              ],
            ),
          ),
        ),
        const InfoBanner(
            'Item dan nominal akan dibaca otomatis. Kamu bisa memeriksa dan mengoreksinya di langkah berikutnya.'),
      ],
    );
  }
}

class _ReceiptPreview extends StatelessWidget {
  const _ReceiptPreview({required this.scanning});

  final bool scanning;

  @override
  Widget build(BuildContext context) {
    Widget line(double width) => Container(
          width: width,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.border,
            borderRadius: BorderRadius.circular(2),
          ),
        );
    return Container(
      width: 110,
      height: 136,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          const Icon(AppIcons.receiptText,
              size: 40, color: AppColors.brandPrimary),
          const SizedBox(height: 11),
          line(70),
          const SizedBox(height: 11),
          line(56),
          const SizedBox(height: 11),
          scanning
              ? const SizedBox(
                  width: 76,
                  height: 2,
                  child: LinearProgressIndicator(
                    color: AppColors.brandPrimary,
                    backgroundColor: AppColors.brandSubtle,
                  ),
                )
              : Container(width: 76, height: 2, color: AppColors.brandPrimary),
        ],
      ),
    );
  }
}
