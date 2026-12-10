import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../state/settings_provider.dart';
import '../widgets/app_logo.dart';

/// İlk açılış: kısa tanıtım ve kullanıcının adı. Ad kaydedilince bir daha gösterilmez.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _controller = TextEditingController();

  bool get _valid => _controller.text.trim().isNotEmpty;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_valid) context.read<SettingsProvider>().setName(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppLogo(size: 76),
                const SizedBox(height: 28),
                Text('EN-TR Sözlük', style: theme.textTheme.displaySmall),
                const SizedBox(height: 6),
                Text('İngilizce · Türkçe',
                    style: theme.textTheme.titleMedium?.copyWith(
                        fontFamily: AppTheme.serif, fontStyle: FontStyle.italic, color: theme.colorScheme.secondary)),
                const SizedBox(height: 12),
                Text(
                  'İngilizce kelimelerin Türkçe karşılıklarını, tanımlarını, okunuşlarını ve örnek cümlelerini '
                  'tek ekranda gör. Beğendiğin kelimeleri defterine kaydet.',
                  style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 36),
                Text('Sana nasıl hitap edelim?', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                TextField(
                  controller: _controller,
                  autofocus: true,
                  maxLength: 30,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(hintText: 'Adın', prefixIcon: Icon(Icons.person_outline), counterText: ''),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(onPressed: _valid ? _submit : null, child: const Text('Başla')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
