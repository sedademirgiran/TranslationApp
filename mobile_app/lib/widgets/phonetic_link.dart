import 'package:material_ui/material_ui.dart';

import '../core/ipa.dart';
import 'pronunciation_sheet.dart';

/// Dokunulabilir okunuş (/θɪŋk/): dokununca kelimenin sesleri Türkçe ipuçlarıyla açıklanır.
/// Okunuşta tanınan ses yoksa düz yazı olarak kalır.
class PhoneticLink extends StatelessWidget {
  const PhoneticLink({super.key, required this.word, required this.phonetic, this.style, this.accent});

  final String word;
  final String phonetic;
  final TextStyle? style;

  /// Altı çizgi ve yardım simgesinin rengi (varsayılan: ana renk).
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = accent ?? theme.colorScheme.primary;
    final textStyle = style ?? theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    if (Ipa.parse(phonetic).isEmpty) return Text(phonetic, style: textStyle);

    return Semantics(
      button: true,
      label: 'Okunuş $phonetic. Sesleri açıklamak için dokun',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => showPronunciationSheet(context, word: word, phonetic: phonetic),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  phonetic,
                  style: textStyle?.copyWith(
                    decoration: TextDecoration.underline,
                    decorationStyle: TextDecorationStyle.dotted,
                    decorationColor: color,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.help_outline, size: 18, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
