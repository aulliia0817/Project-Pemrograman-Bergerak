import 'package:flutter/material.dart';

import '../../data/people.dart';
import '../../routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_text.dart';
import '../../widgets/widgets.dart';
import 'budgeting_widgets.dart';
import 'trip_controller.dart';

/// 13 Buat perjalanan.
class CreateTripScreen extends StatefulWidget {
  const CreateTripScreen({super.key});

  @override
  State<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
  final _name = TextEditingController();
  DateTime _start = DateTime(2026, 12, 12);
  DateTime _end = DateTime(2026, 12, 15);
  final List<Person> _people = [
    People.kamu,
    People.rina,
    People.dimas,
    People.sari,
  ];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool start}) async {
    final initial = start ? _start : _end;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035, 12, 31),
      helpText: start ? 'Tanggal mulai' : 'Tanggal selesai',
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (start) {
        _start = picked;
        if (_end.isBefore(_start)) _end = _start;
      } else {
        _end = picked.isBefore(_start) ? _start : picked;
      }
    });
  }

  Future<void> _addPerson() async {
    final name = await askText(context,
        title: 'Tambah peserta', hint: 'Nama peserta');
    if (name == null || !mounted) return;
    setState(() => _people.add(People.create(name, _people.length)));
  }

  void _create() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      showInfo(context, 'Isi nama perjalanan dulu.');
      return;
    }
    TripController.instance.createTrip(
      name: name,
      start: _start,
      end: _end,
      participants: _people,
    );
    Navigator.of(context).pushReplacementNamed(Routes.tripDetail);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      header: const BackHeader(
        title: 'Buat perjalanan',
        description: 'Split Budgeting',
      ),
      bottom: FixedActions(children: [
        AppButton(label: 'Buat perjalanan', onPressed: _create),
      ]),
      children: [
        AppInputField(
          label: 'Nama perjalanan',
          controller: _name,
          hint: 'Liburan Bali',
          onChanged: (_) => setState(() {}),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppInputField(
                label: 'Mulai',
                value: shortDate(_start),
                onTap: () => _pickDate(start: true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppInputField(
                label: 'Selesai',
                value: shortDate(_end),
                onTap: () => _pickDate(start: false),
              ),
            ),
          ],
        ),
        const SectionHeading('Peserta'),
        DashedAddButton(label: 'Tambah peserta', onPressed: _addPerson),
        Text('Cukup nama saja. Peserta tidak perlu punya akun.',
            style: AppText.caption),
        AppCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: gapped([
              for (var i = 0; i < _people.length; i++) ...[
                if (i > 0) const AppDivider(),
                _ParticipantRow(
                  person: _people[i],
                  onRemove: _people[i].isMe
                      ? null
                      : () => setState(() => _people.removeAt(i)),
                ),
              ],
            ], 12),
          ),
        ),
        InfoBanner('${_people.length} peserta, termasuk kamu'),
      ],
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
                  Text('Pembuat perjalanan', style: AppText.caption),
                ],
              ],
            ),
          ),
          if (onRemove != null)
            SizedBox(
              width: 44,
              height: 44,
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: onRemove,
                child: const Align(
                  alignment: Alignment.centerRight,
                  child: Icon(AppIcons.close,
                      size: 18, color: AppColors.textSecondary),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
