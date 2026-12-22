import 'package:flutter/material.dart';

import '../../data/format.dart';
import '../../routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_text.dart';
import '../../widgets/widgets.dart';
import 'trip_controller.dart';

/// Garis tepi putus-putus (Figma: border dashed).
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(12),
    ).deflate(0.5);
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) => old.color != color;
}

/// "SplitMate/Button/04": tombol tambah bergaris putus-putus.
class DashedAddButton extends StatelessWidget {
  const DashedAddButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _DashedBorderPainter(color: AppColors.brandPrimary),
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

/// Tab Kategori / Saldo / Akhiri yang muncul di layar 14, 17 dan 18a.
class TripTabs extends StatelessWidget {
  const TripTabs({super.key, required this.selectedIndex});

  final int selectedIndex;

  static const _routes = [Routes.tripDetail, Routes.balances, Routes.endTrip];

  @override
  Widget build(BuildContext context) {
    return SegmentedControl(
      options: const ['Kategori', 'Saldo orang', 'Akhiri'],
      selectedIndex: selectedIndex,
      onChanged: (i) {
        if (i == selectedIndex) return;
        Navigator.of(context).pushReplacementNamed(_routes[i]);
      },
    );
  }
}

/// Dialog sederhana untuk mengetik satu teks (mis. nama peserta).
Future<String?> askText(
  BuildContext context, {
  required String title,
  required String hint,
  String action = 'Tambah',
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _TextDialog(title: title, hint: hint, action: action),
  );
}

class _TextDialog extends StatefulWidget {
  const _TextDialog(
      {required this.title, required this.hint, required this.action});

  final String title;
  final String hint;
  final String action;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.white,
      surfaceTintColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(widget.title, style: AppText.sectionTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        onSubmitted: (_) => _submit(),
        style: AppText.regular(14),
        cursorColor: AppColors.brandPrimary,
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: AppText.regular(14, color: AppColors.textSecondary),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Batal',
              style: AppText.semiBold(14, color: AppColors.textSecondary)),
        ),
        TextButton(
          onPressed: _submit,
          child: Text(widget.action,
              style: AppText.semiBold(14, color: AppColors.brandPrimary)),
        ),
      ],
    );
  }
}

/// Rincian "Dana yang dikembalikan" (18a & 18b): sisa kas, cadangan,
/// dan setoran tambahan dari yang saldonya minus.
List<Widget> refundBreakdownRows(Trip trip) {
  Widget row(String label, int value) => Row(
        children: [
          Expanded(child: Text(label, style: AppText.body)),
          const SizedBox(width: 8),
          Text(rupiah(value), style: AppText.medium(13)),
        ],
      );
  return [
    row('Sisa kas bersama', trip.remainingCash),
    if (trip.reserve > 0)
      row('Dana Cadangan yang tidak terpakai', trip.reserve),
    for (final s in trip.settlements)
      if (s.pays) row('Setoran tambahan ${s.person.name}', s.amount),
  ];
}
