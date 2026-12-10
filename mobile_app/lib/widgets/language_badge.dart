import 'package:material_ui/material_ui.dart';

/// Listelerde kelimenin dilini gösteren küçük etiket ("EN" / "TR").
class LanguageBadge extends StatelessWidget {
  const LanguageBadge(this.language, {super.key});

  final String language;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final name = language == 'tr' ? 'Türkçe' : 'İngilizce';
    return Semantics(
      label: name,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: BorderRadius.circular(6)),
        child: Text(
          language.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSecondaryContainer),
        ),
      ),
    );
  }
}
