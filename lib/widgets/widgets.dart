/// Komponen UI bersama SplitMate, diturunkan dari komponen di Figma.
library;

import 'package:flutter/material.dart';

import '../data/people.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_text.dart';

// ---------------------------------------------------------------------------
// Kerangka layar
// ---------------------------------------------------------------------------

/// Kerangka standar: header (opsional) + konten scroll + aksi tetap di bawah
/// atau bottom navigation.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.header,
    required this.children,
    this.bottom,
    this.padding = const EdgeInsets.all(20),
    this.gap = 18,
    this.scrollable = true,
  });

  final Widget? header;
  final List<Widget> children;
  final Widget? bottom;
  final EdgeInsets padding;
  final double gap;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: gapped(children, gap),
      ),
    );
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: bottom == null,
        child: Column(
          children: [
            if (header != null) header!,
            Expanded(
              child: scrollable ? SingleChildScrollView(child: content) : content,
            ),
          ],
        ),
      ),
      bottomNavigationBar: bottom,
    );
  }
}

/// Menyisipkan jarak vertikal di antara widget (setara `gap` di Figma).
List<Widget> gapped(List<Widget> children, double gap) {
  final out = <Widget>[];
  for (var i = 0; i < children.length; i++) {
    if (i > 0) out.add(SizedBox(height: gap));
    out.add(children[i]);
  }
  return out;
}

/// "Back header": tombol kembali + judul 20/Bold, opsional label langkah
/// + progress (alur Split Bill) atau deskripsi (alur Perjalanan).
class BackHeader extends StatelessWidget {
  const BackHeader({
    super.key,
    required this.title,
    this.step,
    this.totalSteps = 5,
    this.flowLabel = 'Split Bill',
    this.description,
    this.onBack,
  });

  final String title;

  /// Nomor langkah (1..totalSteps). Jika diisi, tampil "Langkah x dari y" + progress.
  final int? step;
  final int totalSteps;
  final String flowLabel;
  final String? description;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final hasExtra = step != null || description != null;
    return Container(
      color: AppColors.white,
      padding: EdgeInsets.fromLTRB(20, 0, 20, step != null ? 16 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 48,
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  height: 44,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: onBack ?? () => Navigator.of(context).maybePop(),
                    child: const Align(
                      alignment: Alignment.centerLeft,
                      child: Icon(AppIcons.arrowLeft,
                          size: 22, color: AppColors.textPrimary),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(title,
                      style: AppText.screenTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
          if (hasExtra) const SizedBox(height: 8),
          if (description != null)
            Text(description!, style: AppText.body),
          if (step != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text('Langkah $step dari $totalSteps',
                      style: AppText.caption),
                ),
                Text(flowLabel,
                    style: AppText.semiBold(12, color: AppColors.brandPrimary)),
              ],
            ),
            const SizedBox(height: 8),
            ProgressTrack(value: step! / totalSteps),
          ],
        ],
      ),
    );
  }
}

/// "Fixed actions": area tombol menempel di bawah layar.
class FixedActions extends StatelessWidget {
  const FixedActions({super.key, required this.children, this.note});

  final List<Widget> children;

  /// Teks kecil di atas tombol (mis. di layar Akhiri perjalanan).
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: gapped([
              if (note != null)
                Text(note!,
                    textAlign: TextAlign.center,
                    style: AppText.regular(11, color: AppColors.textSecondary)),
              ...children,
            ], 8),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom navigation (Beranda / Riwayat)
// ---------------------------------------------------------------------------

/// Tab aktif di halaman utama. Diubah dari mana saja lewat [AppBottomNav.goTo].
final ValueNotifier<int> homeTab = ValueNotifier<int>(0);

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.currentIndex, this.onTap});

  final int currentIndex;

  /// Default: kembali ke halaman utama dan buka tab yang dipilih.
  final ValueChanged<int>? onTap;

  /// Kembali ke root lalu pindah tab (0 = Beranda, 1 = Riwayat).
  static void goTo(BuildContext context, int index) {
    homeTab.value = index;
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    Widget tab(int index, IconData icon, String label) {
      final active = index == currentIndex;
      final color = active ? AppColors.brandPrimary : AppColors.textSecondary;
      return Expanded(
        child: InkWell(
          onTap: () => (onTap ?? (i) => goTo(context, i))(index),
          child: SizedBox(
            height: 44,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 22, color: color),
                const SizedBox(height: 3),
                Text(label,
                    style: AppText.label(
                        11, active ? FontWeight.w700 : FontWeight.w500,
                        color: color)),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.only(top: 9, bottom: 8),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            tab(0, AppIcons.house, 'Beranda'),
            tab(1, AppIcons.history, 'Riwayat'),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tombol
// ---------------------------------------------------------------------------

enum AppButtonVariant { primary, secondary }

/// "SplitMate/Button/01" (primary) & "SplitMate/Button/02" (secondary/outline).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
  });

  const AppButton.secondary({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
  }) : variant = AppButtonVariant.secondary;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final primary = variant == AppButtonVariant.primary;
    final enabled = onPressed != null;
    final fg = primary ? AppColors.white : AppColors.brandPrimary;
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Material(
        color: primary ? AppColors.brandPrimary : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
              color: primary ? AppColors.black : AppColors.brandPrimary),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            height: 48,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 19, color: fg),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(label,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.label(14, FontWeight.w600, color: fg)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Kartu & tata letak
// ---------------------------------------------------------------------------

/// Kartu putih bergaris tepi, radius 12, bayangan halus.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color = AppColors.white,
    this.borderColor = AppColors.border,
    this.borderWidth = 1,
    this.shadow = true,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color color;
  final Color borderColor;
  final double borderWidth;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: shadow ? AppColors.cardShadow : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// "Section heading": judul 16/Bold + aksi teks opsional ("Lihat semua").
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: AppText.sectionTitle)),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Text(action!,
                style: AppText.semiBold(12, color: AppColors.brandPrimary)),
          ),
      ],
    );
  }
}

/// "Information banner": latar brand/subtle + ikon info.
class InfoBanner extends StatelessWidget {
  const InfoBanner(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.brandSubtle,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(AppIcons.info, size: 18, color: AppColors.brandDeep),
          const SizedBox(width: 9),
          Expanded(
            child: Text(text,
                style: AppText.regular(12, color: AppColors.brandDeep)),
          ),
        ],
      ),
    );
  }
}

/// Garis pemisah 1px.
class AppDivider extends StatelessWidget {
  const AppDivider({super.key});

  @override
  Widget build(BuildContext context) =>
      Container(height: 1, color: AppColors.border);
}

/// "Progress track": tinggi 5, radius penuh.
class ProgressTrack extends StatelessWidget {
  const ProgressTrack({super.key, required this.value});

  /// 0.0 – 1.0
  final double value;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: 5,
        child: Stack(
          children: [
            Container(color: AppColors.surfaceMuted),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: value.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.brandPrimary,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Financial detail": label kiri, nominal kanan.
class FinancialRow extends StatelessWidget {
  const FinancialRow({
    super.key,
    required this.label,
    required this.amount,
    this.emphasized = false,
    this.labelColor,
    this.amountColor,
  });

  final String label;
  final String amount;

  /// true = baris total (label 15/Bold, nominal 17/Bold).
  final bool emphasized;
  final Color? labelColor;
  final Color? amountColor;

  @override
  Widget build(BuildContext context) {
    final labelStyle = emphasized
        ? AppText.bold(15, color: labelColor ?? AppColors.textPrimary)
        : AppText.regular(13, color: labelColor ?? AppColors.textSecondary);
    final amountStyle = emphasized
        ? AppText.bold(17, color: amountColor ?? AppColors.textPrimary)
        : AppText.semiBold(13, color: amountColor ?? AppColors.textPrimary);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: Text(label, style: labelStyle)),
        const SizedBox(width: 8),
        Text(amount, style: amountStyle),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Badge, avatar, chip, segmented control, toggle
// ---------------------------------------------------------------------------

enum BadgeTone { success, trip, warning, danger, neutral, brand }

/// "Status badge": pil kecil 11/SemiBold.
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.label, {super.key, this.tone = BadgeTone.success});

  final String label;
  final BadgeTone tone;

  static (Color, Color) colors(BadgeTone tone) => switch (tone) {
        BadgeTone.success => (AppColors.successSurface, AppColors.successText),
        BadgeTone.trip => (AppColors.tripSurface, AppColors.tripText),
        BadgeTone.warning => (AppColors.warningSurface, AppColors.warningText),
        BadgeTone.danger => (AppColors.dangerSurface, AppColors.dangerText),
        BadgeTone.neutral => (AppColors.surfaceMuted, AppColors.textSecondary),
        BadgeTone.brand => (AppColors.brandSubtle, AppColors.brandPrimary),
      };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = colors(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: AppText.label(11, FontWeight.w600, color: fg)),
    );
  }
}

/// Avatar bulat dengan inisial. [selected] = tepi brand 2px + centang kecil.
class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.person,
    this.size = 36,
    this.selected = false,
  });

  final Person person;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final fontSize = size <= 28 ? 11.0 : 13.0;
    final circle = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: person.color,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppColors.brandPrimary : AppColors.white,
          width: selected ? 2 : 1,
        ),
      ),
      child: Text(person.initial,
          style: AppText.label(fontSize, FontWeight.w700)),
    );
    if (!selected) return circle;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        circle,
        Positioned(
          right: -4,
          bottom: -4,
          child: Container(
            width: 14,
            height: 14,
            decoration: const BoxDecoration(
              color: AppColors.brandPrimary,
              shape: BoxShape.circle,
            ),
            child: const Icon(AppIcons.check, size: 10, color: AppColors.white),
          ),
        ),
      ],
    );
  }
}

/// "Participant avatars": avatar 28px bertumpuk (geser 21px).
class AvatarStack extends StatelessWidget {
  const AvatarStack({super.key, required this.people, this.size = 28});

  final List<Person> people;
  final double size;

  @override
  Widget build(BuildContext context) {
    final step = size * 0.75;
    return SizedBox(
      height: size,
      width: people.isEmpty ? 0 : step * (people.length - 1) + size,
      child: Stack(
        children: [
          for (var i = 0; i < people.length; i++)
            Positioned(
              left: i * step,
              child: Avatar(person: people[i], size: size),
            ),
        ],
      ),
    );
  }
}

/// "Person choice": avatar yang bisa dipilih + nama di bawahnya.
class PersonChoice extends StatelessWidget {
  const PersonChoice({
    super.key,
    required this.person,
    required this.selected,
    this.onTap,
  });

  final Person person;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Avatar(person: person, selected: selected),
            const SizedBox(height: 4),
            Text(person.name, style: AppText.caption.copyWith(fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

/// "Choice chip": pil 44px; terpilih = latar brand/subtle + centang.
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
    this.showCheck = true,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  /// Tampilkan ikon centang saat terpilih.
  final bool showCheck;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.brandSubtle : AppColors.white,
      shape: StadiumBorder(
        side: BorderSide(
            color: selected ? AppColors.brandPrimary : AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected && showCheck) ...[
                const Icon(AppIcons.check,
                    size: 14, color: AppColors.brandPrimary),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: selected
                    ? AppText.semiBold(12, color: AppColors.brandPrimary)
                    : AppText.medium(12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kumpulan chip yang membungkus ke baris berikut (gap 6).
class ChipWrap extends StatelessWidget {
  const ChipWrap({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 6, runSpacing: 6, children: children);
}

/// "Segmented control": latar surface/muted, segmen aktif putih.
class SegmentedControl extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) const SizedBox(width: 3),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == selectedIndex ? AppColors.white : null,
                    borderRadius: BorderRadius.circular(9),
                    boxShadow:
                        i == selectedIndex ? AppColors.cardShadow : null,
                  ),
                  child: Text(
                    options[i],
                    style: AppText.semiBold(12,
                        color: i == selectedIndex
                            ? AppColors.brandPrimary
                            : AppColors.textSecondary),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Toggle": 44x26, thumb 20.
class AppToggle extends StatelessWidget {
  const AppToggle({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 44,
            height: 26,
            padding: const EdgeInsets.all(3),
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            decoration: BoxDecoration(
              color: value ? AppColors.brandPrimary : AppColors.toggleOff,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Input
// ---------------------------------------------------------------------------

/// "Input field": label 13/SemiBold + kotak input 50px radius 12.
/// Jika [onTap] diisi (mis. pemilih tanggal/dropdown), kotak jadi tombol
/// dengan chevron-down dan menampilkan [value].
class AppInputField extends StatelessWidget {
  const AppInputField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.keyboardType,
    this.onChanged,
    this.onTap,
    this.value,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final String? value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: AppText.semiBold(13)),
        const SizedBox(height: 7),
        if (onTap != null)
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: inputDecorationBox(),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value ?? hint ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.regular(14,
                          color: value == null
                              ? AppColors.textSecondary
                              : AppColors.textPrimary),
                    ),
                  ),
                  const Icon(AppIcons.chevronDown,
                      size: 18, color: AppColors.textSecondary),
                ],
              ),
            ),
          )
        else
          AppTextBox(
            controller: controller,
            hint: hint,
            keyboardType: keyboardType,
            onChanged: onChanged,
          ),
      ],
    );
  }
}

BoxDecoration inputDecorationBox() => BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border),
    );

/// Kotak teks polos (dipakai juga di baris item input manual).
class AppTextBox extends StatelessWidget {
  const AppTextBox({
    super.key,
    this.controller,
    this.hint,
    this.keyboardType,
    this.onChanged,
    this.height = 50,
    this.textAlign = TextAlign.start,
    this.fontSize = 14,
  });

  final TextEditingController? controller;
  final String? hint;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final double height;
  final TextAlign textAlign;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c),
        );
    return SizedBox(
      height: height,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        onChanged: onChanged,
        textAlign: textAlign,
        textAlignVertical: TextAlignVertical.center,
        style: AppText.regular(fontSize),
        cursorColor: AppColors.brandPrimary,
        decoration: InputDecoration(
          isDense: true,
          hintText: hint,
          hintStyle: AppText.regular(fontSize, color: AppColors.textSecondary),
          filled: true,
          fillColor: AppColors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          enabledBorder: border(AppColors.border),
          focusedBorder: border(AppColors.brandPrimary),
          border: border(AppColors.border),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Kartu yang dipakai di beberapa layar
// ---------------------------------------------------------------------------

/// "Mode choice card": ikon 44 + eyebrow/judul/deskripsi + chevron.
class ModeChoiceCard extends StatelessWidget {
  const ModeChoiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.eyebrow,
    this.highlighted = false,
    this.onTap,
  });

  final IconData icon;
  final String? eyebrow;
  final String title;
  final String description;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      shadow: false,
      color: highlighted ? AppColors.brandSubtle : AppColors.white,
      borderColor: highlighted ? AppColors.brandPrimary : AppColors.border,
      borderWidth: highlighted ? 1.5 : 1,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 24, color: AppColors.brandPrimary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: gapped([
                if (eyebrow != null)
                  Text(eyebrow!,
                      style: AppText.bold(10, color: AppColors.brandPrimary)),
                Text(title, style: AppText.bold(15)),
                Text(description, style: AppText.caption),
              ], 4),
            ),
          ),
          const SizedBox(width: 14),
          const Icon(AppIcons.chevronRight,
              size: 16, color: AppColors.textPrimary),
        ],
      ),
    );
  }
}

/// "History card": judul + badge + chevron, deskripsi opsional,
/// status + nominal, avatar opsional.
class HistoryCard extends StatelessWidget {
  const HistoryCard({
    super.key,
    required this.title,
    required this.badge,
    required this.status,
    required this.amount,
    this.badgeTone = BadgeTone.success,
    this.statusColor = AppColors.textSecondary,
    this.description,
    this.people,
    this.onTap,
  });

  final String title;
  final String badge;
  final BadgeTone badgeTone;
  final String? description;
  final String status;
  final Color statusColor;
  final String amount;
  final List<Person>? people;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: gapped([
          Row(
            children: [
              Expanded(child: Text(title, style: AppText.bold(14))),
              const SizedBox(width: 8),
              StatusBadge(badge, tone: badgeTone),
              const SizedBox(width: 8),
              const Icon(AppIcons.chevronRight,
                  size: 16, color: AppColors.textSecondary),
            ],
          ),
          if (description != null)
            Text(description!, style: AppText.caption),
          Row(
            children: [
              Expanded(
                child: Text(status,
                    style: AppText.regular(12, color: statusColor)),
              ),
              const SizedBox(width: 8),
              Text(amount, style: AppText.bold(16)),
            ],
          ),
          if (people != null && people!.isNotEmpty)
            AvatarStack(people: people!),
        ], 12),
      ),
    );
  }
}

/// Snackbar sederhana untuk aksi yang belum punya layar (mis. kamera).
void showInfo(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message, style: AppText.regular(13, color: AppColors.white)),
      backgroundColor: AppColors.brandDeep,
      behavior: SnackBarBehavior.floating,
    ));
}
