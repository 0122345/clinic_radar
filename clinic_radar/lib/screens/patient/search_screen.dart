import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../core/config.dart';
import '../../core/theme.dart';
import '../../data/models/medicine.dart';
import '../../provider/search_provider.dart';
import '../../provider/settings_provider.dart';
import '../../routes.dart';
import '../../widget/info_note.dart';
import '../../widget/neu_card.dart';
import 'status_legend.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final _controller = TextEditingController(text: context.read<SearchProvider>().query);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _open(Medicine medicine) async {
    final nav = Navigator.of(context);
    await context.read<SearchProvider>().open(medicine);
    nav.pushNamed(Routes.results);
  }

  @override
  Widget build(BuildContext context) {
    final search = context.watch<SearchProvider>();
    final t = context.watch<SettingsProvider>().t;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Row(
              children: [
                Expanded(child: _field(search, t('searchHint'))),
                TextButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(t('cancel'), style: AppText.body.copyWith(color: AppColors.teal)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (search.loading) const LinearProgressIndicator(color: AppColors.teal),
            if (search.error != null) Text(search.error!, style: AppText.small),
            if (search.results.isNotEmpty) _Results(search: search, onOpen: _open),
            const SizedBox(height: 22),
            const StatusLegend(),
            const SizedBox(height: 16),
            const InfoNote(
              dark: true,
              icon: Icons.sms_outlined,
              title: 'No smartphone? Send an SMS',
              text: 'Text AMOX KIMIRONKO to ${AppConfig.shortCode}. Checks are free.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(SearchProvider search, String hint) {
    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.teal, width: 2),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: AppColors.teal),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _controller,
              autofocus: true,
              onChanged: search.type,
              style: AppText.body.copyWith(fontSize: 16),
              decoration: InputDecoration(border: InputBorder.none, hintText: hint),
            ),
          ),
          if (_controller.text.isNotEmpty)
            IconButton(
              tooltip: 'Clear search',
              icon: const Icon(Icons.close_rounded, size: 18),
              onPressed: () => setState(() {
                _controller.clear();
                search.clear();
              }),
            ),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.search, required this.onOpen});

  final SearchProvider search;
  final ValueChanged<Medicine> onOpen;

  @override
  Widget build(BuildContext context) {
    return NeuCard(
      radius: 22,
      depth: 6,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final medicine in search.results)
            ListTile(
              onTap: () => onOpen(medicine),
              title: Text(medicine.label, style: AppText.body),
              subtitle: Text(medicine.subtitle, style: AppText.small.copyWith(fontSize: 12)),
              trailing: _centres(medicine),
            ),
        ],
      ),
    );
  }

  Widget _centres(Medicine medicine) {
    final (bg, fg, text) = medicine.hospitalOnly
        ? (const Color(0x1212302A), AppColors.ink, 'Hospital')
        : medicine.centres > 1
            ? (AppColors.okBg, AppColors.okFg, '${medicine.centres} centres')
            : (AppColors.lowBg, AppColors.lowFg, '${medicine.centres} centre');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(text, style: AppText.label.copyWith(color: fg, fontSize: 11)),
    );
  }
}
