import 'package:flutter/material.dart';

import '../../data/people.dart';
import '../../routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_text.dart';
import '../../widgets/widgets.dart';
import 'split_bill_controller.dart';
import 'split_bill_widgets.dart';

/// 06 Pilih teman — siapa saja yang ikut patungan.
class PickFriendsScreen extends StatelessWidget {
  const PickFriendsScreen({super.key});

  Future<void> _addFriend(BuildContext context) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _AddFriendDialog(),
    );
    if (name == null || name.trim().isEmpty) return;
    SplitBillController.instance.addParticipant(name.trim());
  }

  @override
  Widget build(BuildContext context) {
    final c = SplitBillController.instance;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final people = c.participants;
        return AppScaffold(
          header: const BackHeader(title: 'Pilih teman', step: 3),
          bottom: FixedActions(
            children: [
              AppButton(
                label: 'Lanjut bagi item',
                onPressed: people.length < 2
                    ? null
                    : () => Navigator.of(context).pushNamed(Routes.assignItems),
              ),
            ],
          ),
          children: [
            Text('Siapa saja yang ikut patungan kali ini?',
                style: AppText.regular(14, color: AppColors.textSecondary)),
            DashedAddButton(
              label: 'Tambah teman baru',
              onPressed: () => _addFriend(context),
            ),
            const SectionHeading('Ikut di tagihan ini'),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: gapped([
                  for (var i = 0; i < people.length; i++) ...[
                    if (i > 0) const AppDivider(),
                    _ParticipantRow(
                      person: people[i],
                      onRemove: people[i].isMe
                          ? null
                          : () => c.removeParticipant(people[i].id),
                    ),
                  ],
                ], 12),
              ),
            ),
            InfoBanner(people.length > 1
                ? '${people.length} orang ikut, termasuk kamu.'
                : 'Tambahkan minimal satu teman untuk patungan.'),
          ],
        );
      },
    );
  }
}

class _ParticipantRow extends StatelessWidget {
  const _ParticipantRow({required this.person, this.onRemove});

  final Person person;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(
        children: [
          Avatar(person: person),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(person.name, style: AppText.semiBold(14)),
                if (person.isMe) ...[
                  const SizedBox(height: 2),
                  Text('Pembuat tagihan', style: AppText.caption),
                ],
              ],
            ),
          ),
          if (onRemove != null) ...[
            const SizedBox(width: 12),
            SizedBox(
              width: 44,
              height: 44,
              child: InkWell(
                onTap: onRemove,
                borderRadius: BorderRadius.circular(22),
                child: const Align(
                  alignment: Alignment.centerRight,
                  child: Icon(AppIcons.close,
                      size: 18, color: AppColors.textSecondary),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AddFriendDialog extends StatefulWidget {
  const _AddFriendDialog();

  @override
  State<_AddFriendDialog> createState() => _AddFriendDialogState();
}

class _AddFriendDialogState extends State<_AddFriendDialog> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop(_name.text);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.white,
      surfaceTintColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Tambah teman baru', style: AppText.screenTitle),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppInputField(
              label: 'Nama teman',
              controller: _name,
              hint: 'Mis. Budi',
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: AppButton.secondary(
                    label: 'Batal',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: AppButton(label: 'Tambah', onPressed: _submit)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
