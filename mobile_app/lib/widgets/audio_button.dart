import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/audio_service.dart';

/// Telaffuzu dinletir: ses dosyası yoksa cihazın metin okuma motoru kullanılır.
class AudioButton extends StatelessWidget {
  const AudioButton({super.key, required this.word, this.audioUrl, this.language = 'en', this.filled = false});

  final String word;
  final String? audioUrl;
  final String language;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    void play() => context.read<AudioService>().speak(word, audioUrl: audioUrl, language: language);
    const icon = Icon(Icons.volume_up_outlined);
    return filled
        ? IconButton.filledTonal(tooltip: 'Dinle', onPressed: play, icon: icon)
        : IconButton(tooltip: 'Dinle', onPressed: play, icon: icon);
  }
}
