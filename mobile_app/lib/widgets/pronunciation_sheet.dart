import 'package:material_ui/material_ui.dart';

import '../core/ipa.dart';
import '../screens/ipa_guide_screen.dart';
import 'phoneme_widgets.dart';

/// Kelimenin okunuşunu seslerine ayırıp her sesi Türkçe ipucuyla gösteren alt pencere.
Future<void> showPronunciationSheet(BuildContext context, {required String word, required String phonetic}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8),
      child: PronunciationSheet(word: word, phonetic: phonetic),
    ),
  );
}

void openIpaGuide(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const IpaGuideScreen()));

class PronunciationSheet extends StatelessWidget {
  const PronunciationSheet({super.key, required this.word, required this.phonetic});

  final String word;
  final String phonetic;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sounds = Ipa.distinctSounds(phonetic);
    final hard = sounds.where((p) => p.notInTurkish).length;

    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        children: [
          Text('“$word” nasıl okunur?', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(phonetic, style: theme.textTheme.headlineSmall?.copyWith(color: scheme.primary)),
          const SizedBox(height: 4),
          Text(
            hard == 0
                ? 'Bu kelimedeki seslerin hepsinin Türkçede yakın bir karşılığı var.'
                : 'Bu kelimede Türkçede olmayan $hard ses var; “Türkçede yok” etiketli seslere dikkat.',
            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          for (final p in sounds)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: PhonemeSymbol(p, size: 46),
              title: Wrap(
                spacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ExampleWord(p.examples.first, style: theme.textTheme.titleMedium),
                  if (p.like != null)
                    Text('≈ ${p.like}', style: theme.textTheme.titleSmall?.copyWith(color: scheme.primary)),
                  if (p.notInTurkish) const NotInTurkishTag(),
                ],
              ),
              subtitle: Text(p.hint, maxLines: 3, overflow: TextOverflow.ellipsis),
              trailing: PhonemeSoundButton(p),
              onTap: () => showPhonemeSheet(context, p),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              // Pencere kapanınca bu context geçersiz olur; aynı Navigator önceden alınır.
              final navigator = Navigator.of(context);
              navigator.pop();
              navigator.push(MaterialPageRoute(builder: (_) => const IpaGuideScreen()));
            },
            icon: const Icon(Icons.calendar_view_month),
            label: const Text('Tüm sesler: Okunuş rehberi'),
          ),
        ],
      ),
    );
  }
}
