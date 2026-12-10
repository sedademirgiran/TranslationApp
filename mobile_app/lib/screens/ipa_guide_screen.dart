import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../data/phonemes.dart';
import '../widgets/phoneme_widgets.dart';
import '../widgets/section_label.dart';

enum _GuideView { table, list }

/// Okunuş rehberi: İngilizcenin sesleri, IPA sembolleri ve Türkçe okunuş ipuçları.
/// İki görünüm vardır: takvim gibi bir tablo (tüm sesler bir bakışta) ve ayrıntılı liste.
class IpaGuideScreen extends StatefulWidget {
  const IpaGuideScreen({super.key});

  @override
  State<IpaGuideScreen> createState() => _IpaGuideScreenState();
}

class _IpaGuideScreenState extends State<IpaGuideScreen> {
  var _view = _GuideView.table;
  var _onlyNew = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final newCount = phonemes.where((p) => p.notInTurkish).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Okunuş rehberi')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text('İngilizcenin ${phonemes.length} sesi', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'Sözlükteki /…/ arasındaki okunuşlar IPA (Uluslararası Fonetik Alfabe) ile yazılır; '
            'her sembol tek bir sesi gösterir. Bir sese dokun: açıklamasını oku, kaydını dinle.',
            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
          ),
          const SizedBox(height: 16),
          SegmentedButton<_GuideView>(
            segments: const [
              ButtonSegment(value: _GuideView.table, icon: Icon(Icons.calendar_view_month), label: Text('Tablo')),
              ButtonSegment(value: _GuideView.list, icon: Icon(Icons.view_agenda_outlined), label: Text('Liste')),
            ],
            selected: {_view},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _view = s.first),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: FilterChip(
              label: Text('Yalnızca Türkçede olmayanlar ($newCount)'),
              selected: _onlyNew,
              onSelected: (v) => setState(() => _onlyNew = v),
            ),
          ),
          for (final group in PhonemeGroup.values) ..._group(group),
          if (_view == _GuideView.table) ...[const SizedBox(height: 14), const _Legend()],
          const SizedBox(height: 28),
          const SectionLabel('Okunuş işaretleri'),
          const SizedBox(height: 8),
          for (final m in ipaMarks) _MarkRow(mark: m),
          const SizedBox(height: 20),
          Text(
            'Ses kayıtları: Wikimedia Commons. Yazarlar ve lisanslar: Ayarlar › Kaynaklar ve lisanslar.',
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  List<Widget> _group(PhonemeGroup group) {
    final items = phonemes.where((p) => p.group == group && (!_onlyNew || p.notInTurkish)).toList();
    if (items.isEmpty) return const [];
    return [
      const SizedBox(height: 20),
      if (_view == _GuideView.table)
        _MonthTable(title: group.label, items: items)
      else ...[
        SectionLabel(group.label),
        const SizedBox(height: 10),
        for (final p in items)
          Padding(padding: const EdgeInsets.only(bottom: 10), child: PhonemeCard(phoneme: p)),
      ],
    ];
  }
}

/// Takvim sayfası gibi: üstte başlık bandı, altında eşit hücreler. Her hücre bir ses.
class _MonthTable extends StatelessWidget {
  const _MonthTable({required this.title, required this.items});

  final String title;
  final List<Phoneme> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final band = dark ? scheme.primaryContainer : AppTheme.navy;
    final onBand = dark ? scheme.onPrimaryContainer : AppTheme.paper;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: band,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(title,
                      style: theme.textTheme.titleLarge?.copyWith(color: onBand, fontWeight: FontWeight.w700)),
                ),
                Text('${items.length} ses', style: theme.textTheme.labelLarge?.copyWith(color: onBand)),
              ],
            ),
          ),
          LayoutBuilder(builder: (context, constraints) {
            // Hücre genişliği ~72 px: telefonda 4–5, tablette daha çok sütun.
            final columns = (constraints.maxWidth / 72).floor().clamp(4, 10);
            final textScale = MediaQuery.textScalerOf(context).scale(1);
            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(6),
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              // Büyük yazı boyutunda hücre uzar, içerik taşmaz.
              childAspectRatio: 0.82 / textScale.clamp(1.0, 1.6),
              children: [
                for (final p in items) _DayCell(phoneme: p, number: phonemes.indexOf(p) + 1),
              ],
            );
          }),
        ],
      ),
    );
  }
}

/// Takvimdeki gün hücresi: köşede sıra numarası, ortada sembol, altta örnek kelime.
class _DayCell extends StatelessWidget {
  const _DayCell({required this.phoneme, required this.number});

  final Phoneme phoneme;
  final int number;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = phoneme;
    final background = p.notInTurkish ? scheme.secondaryContainer : scheme.surfaceContainerLow;
    final foreground = p.notInTurkish ? scheme.onSecondaryContainer : scheme.onSurface;

    return Semantics(
      button: true,
      label: 'Ses ${p.symbol}, örnek ${p.firstExampleWord}${p.notInTurkish ? ', Türkçede yok' : ''}',
      excludeSemantics: true,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => showPhonemeSheet(context, p),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 4, 6, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('$number',
                    style: theme.textTheme.labelSmall?.copyWith(color: foreground.withValues(alpha: 0.6))),
                Expanded(
                  child: FittedBox(
                    child: Text(p.symbol,
                        style: TextStyle(
                            fontFamily: AppTheme.serif, fontSize: 26, fontWeight: FontWeight.w700, color: foreground)),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(p.firstExampleWord,
                      maxLines: 1,
                      style: theme.textTheme.labelSmall
                          ?.copyWith(fontFamily: AppTheme.serif, color: foreground.withValues(alpha: 0.8))),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget item(Color color, String text) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: scheme.outlineVariant),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(child: Text(text, style: theme.textTheme.bodySmall)),
          ],
        );
    return Wrap(
      spacing: 18,
      runSpacing: 6,
      children: [
        item(scheme.secondaryContainer, 'Türkçede yok'),
        item(scheme.surfaceContainerLow, 'Türkçede benzeri var'),
      ],
    );
  }
}

/// Liste görünümündeki kart: sembol, Türkçe karşılık, ipucu, örnekler ve sesi dinleme düğmesi.
class PhonemeCard extends StatelessWidget {
  const PhonemeCard({super.key, required this.phoneme});

  final Phoneme phoneme;

  @override
  Widget build(BuildContext context) {
    final p = phoneme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 6, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PhonemeSymbol(p),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (p.like != null || p.notInTurkish) ...[PhonemeBadges(p), const SizedBox(height: 4)],
                  PhonemeDetails(p),
                ],
              ),
            ),
            PhonemeSoundButton(p),
          ],
        ),
      ),
    );
  }
}

class _MarkRow extends StatelessWidget {
  const _MarkRow({required this.mark});

  final IpaMark mark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            child: Text(mark.mark,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.primary)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: '${mark.title}. ', style: const TextStyle(fontWeight: FontWeight.w700)),
                TextSpan(text: mark.description),
              ]),
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
