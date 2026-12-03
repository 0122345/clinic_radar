import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models/forecast.dart';
import '../../data/models/medicine.dart';
import '../../data/models/stock_count.dart';
import '../../provider/count_provider.dart';
import '../../widget/buttons.dart';
import '../../widget/choice_tile.dart';

typedef CheckAnswer = ({bool editAgain, int? addReceived, String note});

Future<CheckAnswer?> showCountCheck(
  BuildContext context,
  Medicine medicine,
  Forecast last,
  StockCount count,
  CountIssue issue,
) =>
    showModalBottomSheet<CheckAnswer>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xF2F6F9F7),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(34))),
      builder: (_) => _CountCheck(medicine: medicine, last: last, count: count, issue: issue),
    );

class _CountCheck extends StatefulWidget {
  const _CountCheck({
    required this.medicine,
    required this.last,
    required this.count,
    required this.issue,
  });

  final Medicine medicine;
  final Forecast last;
  final StockCount count;
  final CountIssue issue;

  @override
  State<_CountCheck> createState() => _CountCheckState();
}

class _CountCheckState extends State<_CountCheck> {
  late String _pick = widget.issue == CountIssue.roseWithoutDelivery ? 'delivery' : 'right';

  int get _difference => widget.count.onHand - widget.last.onHand;

  String get _problem => widget.issue == CountIssue.roseWithoutDelivery
      ? 'went from ${widget.last.onHand} to ${widget.count.onHand} since the last count, but no delivery is recorded.'
      : 'is more than 3 times the usual monthly use (~${widget.last.monthlyUse}).';

  void _continue() {
    final CheckAnswer answer = switch (_pick) {
      'delivery' => (editAgain: false, addReceived: _difference, note: 'Delivery added at count check'),
      'miscount' => (editAgain: true, addReceived: null, note: ''),
      _ => (editAgain: false, addReceived: null, note: 'Confirmed by store manager at count check'),
    };
    Navigator.of(context).pop(answer);
  }

  @override
  Widget build(BuildContext context) {
    final options = [
      if (widget.issue == CountIssue.roseWithoutDelivery)
        ('delivery', 'A delivery arrived', 'Add $_difference under Received so the forecast stays right'),
      ('miscount', 'I miscounted', 'Go back and edit the amount on hand'),
      ('right', 'The count is right', 'Save it with a note for the district pharmacist'),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Check this count', style: AppText.title),
          const SizedBox(height: 8),
          Text.rich(TextSpan(children: [
            TextSpan(text: '${widget.medicine.label} ', style: AppText.body),
            TextSpan(text: _problem, style: AppText.small),
          ])),
          const SizedBox(height: 16),
          for (final (id, title, sub) in options) ...[
            ChoiceTile(title: title, subtitle: sub, selected: _pick == id, onTap: () => setState(() => _pick = id)),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 8),
          Row(children: [
            SizedBox(width: 100, child: SoftButton(label: 'Back', onPressed: () => Navigator.pop(context))),
            const SizedBox(width: 10),
            Expanded(child: PrimaryButton(label: 'Continue', onPressed: _continue)),
          ]),
        ],
      ),
    );
  }
}
