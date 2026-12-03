import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../core/config.dart';
import '../../core/theme.dart';
import '../../data/models/facility_status.dart';
import '../../data/models/medicine.dart';
import '../../provider/watchlist_provider.dart';
import '../../widget/async_body.dart';
import '../../widget/buttons.dart';
import '../../widget/neu_field.dart';

Future<void> showConsentSheet(
  BuildContext context,
  Medicine medicine,
  List<FacilityStatus> centres,
) =>
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xEBF6F9F7),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(34))),
      builder: (_) => ConsentSheet(medicine: medicine, centres: centres),
    );

class ConsentSheet extends StatefulWidget {
  const ConsentSheet({super.key, required this.medicine, required this.centres});

  final Medicine medicine;
  final List<FacilityStatus> centres;

  @override
  State<ConsentSheet> createState() => _ConsentSheetState();
}

class _ConsentSheetState extends State<ConsentSheet> {
  final _phone = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _agreed = false;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _subscribe() async {
    if (!_form.currentState!.validate()) return;
    final nav = Navigator.of(context);
    final error = await context.read<WatchlistProvider>().subscribe(
          phone: '+250${_phone.text}',
          medicine: widget.medicine,
          facilityIds: widget.centres.map((c) => c.facilityId).toList(),
        );
    if (!mounted) return;
    if (error != null) return showMessage(context, error);
    nav.pop();
    showMessage(context, "Subscribed. We'll text you when it's back.");
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<WatchlistProvider>().busy;
    return Padding(
      padding: EdgeInsets.fromLTRB(22, 12, 22, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 5, decoration: BoxDecoration(
              color: const Color(0x3812302A), borderRadius: BorderRadius.circular(3)))),
            const SizedBox(height: 14),
            Text("Get an SMS when ${widget.medicine.label} is back", style: AppText.heading.copyWith(fontSize: 22)),
            Text('At any centre within ${AppConfig.radiusKm} km', style: AppText.small),
            const SizedBox(height: 16),
            NeuField(
              label: 'Phone number',
              controller: _phone,
              prefix: '+250',
              keyboard: TextInputType.phone,
              digitsOnly: true,
              maxLength: 9,
              validator: (v) => (v ?? '').length == 9 ? null : 'Enter the 9 digits after +250',
            ),
            const SizedBox(height: 14),
            const _Keeps(),
            CheckboxListTile(
              value: _agreed,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: AppColors.teal,
              onChanged: (v) => setState(() => _agreed = v ?? false),
              title: Text('I agree to get SMS about this medicine. Up to 3 medicines per phone number.',
                  style: AppText.small.copyWith(color: AppColors.ink, fontWeight: FontWeight.w700)),
            ),
            Row(children: [
              SizedBox(width: 110, child: SoftButton(label: 'Not now', onPressed: () => Navigator.pop(context))),
              const SizedBox(width: 10),
              Expanded(child: PrimaryButton(label: 'Subscribe', busy: busy, onPressed: _agreed ? _subscribe : null)),
            ]),
          ],
        ),
      ),
    );
  }
}

class _Keeps extends StatelessWidget {
  const _Keeps();

  @override
  Widget build(BuildContext context) {
    Widget line(IconData icon, Color color, String text) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: AppText.small.copyWith(color: AppColors.ink))),
          ]),
        );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('What we keep', style: AppText.label),
        line(Icons.check_rounded, AppColors.okFg, 'Your phone number, this medicine and the centres you chose'),
        line(Icons.close_rounded, AppColors.outFg, 'No name, no health records, never shared or sold'),
        line(Icons.schedule_rounded, AppColors.teal,
            'Text STOP to ${AppConfig.shortCode} any time. We delete it within 24 hours.'),
      ]),
    );
  }
}
