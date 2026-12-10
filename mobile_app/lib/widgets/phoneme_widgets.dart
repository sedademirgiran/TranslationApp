import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../data/phonemes.dart';
import '../screens/word_detail_screen.dart';
import '../services/audio_service.dart';

/// IPA sembolü, serif yazıyla kare kutu içinde. Türkçede olmayan sesler bordo tonla gösterilir.
class PhonemeSymbol extends StatelessWidget {
  const PhonemeSymbol(this.phoneme, {super.key, this.size = 52});

  final Phoneme phoneme;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: phoneme.notInTurkish ? scheme.secondaryContainer : scheme.primaryContainer,
        borderRadius: BorderRadius.circular(size * 0.24),
      ),
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            phoneme.symbol,
            semanticsLabel: 'Ses ${phoneme.symbol}',
            style: TextStyle(
              fontFamily: AppTheme.serif,
              fontSize: size * 0.46,
              fontWeight: FontWeight.w700,
              color: phoneme.notInTurkish ? scheme.onSecondaryContainer : scheme.onPrimaryContainer,
            ),
          ),
        ),
      ),
    );
  }
}

/// Sesin kaydını çalar. Kelime okunmaz, yalnızca sesin kendisi duyulur.
class PhonemeSoundButton extends StatelessWidget {
  const PhonemeSoundButton(this.phoneme, {super.key, this.filled = false});

  final Phoneme phoneme;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    void play() => context.read<AudioService>().playAssets(phoneme.audioAssets);
    final tooltip = '${phoneme.symbol} sesini dinle';
    const icon = Icon(Icons.volume_up_outlined);
    return filled
        ? FilledButton.icon(onPressed: play, icon: icon, label: Text('${phoneme.symbol} sesini dinle'))
        : IconButton(tooltip: tooltip, onPressed: play, icon: icon);
  }
}

/// "[th]ink" → "think", sesi veren harfler vurgulu.
class ExampleWord extends StatelessWidget {
  const ExampleWord(this.example, {super.key, this.style});

  final String example;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final spans = <TextSpan>[];
    for (final m in RegExp(r'\[([^\]]+)\]|[^\[]+').allMatches(example)) {
      final marked = m.group(1);
      spans.add(marked == null
          ? TextSpan(text: m.group(0))
          : TextSpan(
              text: marked,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: scheme.secondary,
                decoration: TextDecoration.underline,
                decorationColor: scheme.secondary,
              ),
            ));
    }
    return Text.rich(
      TextSpan(children: spans),
      semanticsLabel: Phoneme.plainExample(example),
      style: (style ?? const TextStyle()).copyWith(fontFamily: AppTheme.serif),
    );
  }
}

/// "Türkçede yok" etiketi.
class NotInTurkishTag extends StatelessWidget {
  const NotInTurkishTag({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.priority_high_rounded, size: 14, color: theme.colorScheme.secondary),
        const SizedBox(width: 2),
        Flexible(
          child: Text('Türkçede yok',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.secondary,
                fontWeight: FontWeight.w700,
              )),
        ),
      ],
    );
  }
}

/// Türkçedeki en yakın ses ve "Türkçede yok" etiketi yan yana.
class PhonemeBadges extends StatelessWidget {
  const PhonemeBadges(this.phoneme, {super.key});

  final Phoneme phoneme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 10,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (phoneme.like != null)
          Text('≈ ${phoneme.like}',
              style: theme.textTheme.titleMedium?.copyWith(
                  fontFamily: AppTheme.serif, fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
        if (phoneme.notInTurkish) const NotInTurkishTag(),
      ],
    );
  }
}

/// Bir sesin açıklaması: ipucu, örnek kelimeler (dokununca kelime detayı açılır), kayıt notu ve diğer yazımlar.
class PhonemeDetails extends StatelessWidget {
  const PhonemeDetails(this.phoneme, {super.key});

  final Phoneme phoneme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = phoneme;
    // "ɡ" (IPA) ile "g" ekranda aynı göründüğü için bu yazım listelenmez.
    final aliases = p.aliases.where((a) => a != 'g').toList();
    final note = theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(p.hint, style: theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final e in p.examples)
              ActionChip(
                label: ExampleWord(e),
                visualDensity: VisualDensity.compact,
                tooltip: '${Phoneme.plainExample(e)} kelimesini aç',
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => WordDetailScreen(word: Phoneme.plainExample(e)))),
              ),
          ],
        ),
        if (p.isCombinedRecording) ...[
          const SizedBox(height: 8),
          Text('Kayıtta iki ünlü art arda çalınır; konuşmada ses birinden diğerine kesintisiz kayar.', style: note),
        ],
        if (aliases.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text('Diğer yazımlar: ${aliases.join('  ')}', style: note),
        ],
      ],
    );
  }
}

/// Bir sesin ayrıntısını alttan açılan pencerede gösterir.
Future<void> showPhonemeSheet(BuildContext context, Phoneme phoneme) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.85),
      child: SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            Row(
              children: [
                PhonemeSymbol(phoneme, size: 72),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(phoneme.group.label, style: Theme.of(sheetContext).textTheme.labelLarge),
                      const SizedBox(height: 4),
                      PhonemeBadges(phoneme),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Align(alignment: Alignment.centerLeft, child: PhonemeSoundButton(phoneme, filled: true)),
            const SizedBox(height: 16),
            PhonemeDetails(phoneme),
          ],
        ),
      ),
    ),
  );
}
