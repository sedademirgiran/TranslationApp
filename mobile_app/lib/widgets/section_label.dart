import 'package:material_ui/material_ui.dart';

/// Basılı sözlüklerdeki gibi aralıklı büyük harfli bölüm başlığı ve yanında ince çizgi.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.action, this.padding = EdgeInsets.zero});

  final String text;
  final Widget? action;
  final EdgeInsetsGeometry padding;

  /// Türkçe büyük harf: "i" → "İ", "ı" → "I" (Dart'ın toUpperCase'i "i"yi "I" yapar).
  static String upperTr(String s) => s.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: padding,
      // Büyük yazı boyutunda başlık satırın en çok %70'ini (yanında düğme varsa %60'ını) kaplar ve alt satıra geçer;
      // çizgi kalan alanı doldurur.
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth * (action == null ? 0.7 : 0.6)),
              child: Text(
                upperTr(text),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.secondary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.6,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Divider(color: theme.colorScheme.outlineVariant)),
            if (action != null) ...[const SizedBox(width: 4), action!],
          ],
        ),
      ),
    );
  }
}
