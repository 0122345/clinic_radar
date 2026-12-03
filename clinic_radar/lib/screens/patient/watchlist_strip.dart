import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../data/models/medicine.dart';
import '../../data/models/public_status.dart';
import '../../provider/search_provider.dart';
import '../../provider/watchlist_provider.dart';
import '../../routes.dart';
import '../../widget/neu_card.dart';
import '../../widget/status_pill.dart';

class WatchlistStrip extends StatelessWidget {
  const WatchlistStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final meds = context.watch<WatchlistProvider>().items;
    if (meds.isEmpty) {
      return Text(
        'Watch a medicine to get a message when it is back near you.',
        style: AppText.small,
      );
    }
    return SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: meds.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, i) => _WatchCard(medicine: meds[i]),
      ),
    );
  }
}

class _WatchCard extends StatelessWidget {
  const _WatchCard({required this.medicine});

  final Medicine medicine;

  @override
  Widget build(BuildContext context) {
    final status = medicine.centres > 1 ? PublicStatus.available : PublicStatus.low;
    return SizedBox(
      width: 210,
      child: NeuCard(
        radius: 22,
        depth: 6,
        padding: const EdgeInsets.all(16),
        onTap: () async {
          final nav = Navigator.of(context);
          await context.read<SearchProvider>().open(medicine);
          nav.pushNamed(Routes.results);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusPill(status),
            const SizedBox(height: 10),
            Text(medicine.label, style: AppText.body.copyWith(fontSize: 16)),
            const SizedBox(height: 4),
            Text('${medicine.centres} centres nearby', style: AppText.small),
          ],
        ),
      ),
    );
  }
}
