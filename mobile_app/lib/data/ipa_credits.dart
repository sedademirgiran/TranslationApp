/// Okunuş rehberindeki ses kayıtlarının kaynağı (Wikimedia Commons).
/// `assets/ipa/audio/credits.json` dosyasından üretilmiştir; CC BY-SA lisansı atıf gerektirir.
library;

class IpaRecordingCredit {
  const IpaRecordingCredit(this.id, this.title, this.author, this.license, this.source);

  /// Uygulamadaki dosya adı: `assets/ipa/audio/<id>.mp3`
  final String id;

  /// Commons dosya adı: "File:Voiceless dental fricative.ogg"
  final String title;
  final String author;
  final String license;
  final String source;
}

const ipaRecordingCredits = <IpaRecordingCredit>[
  IpaRecordingCredit('alveolar_approximant', 'Alveolar approximant.ogg', 'Erutuon', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Alveolar_approximant.ogg'),
  IpaRecordingCredit('alveolar_lateral_approximant', 'Alveolar lateral approximant.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Alveolar_lateral_approximant.ogg'),
  IpaRecordingCredit('alveolar_nasal', 'Alveolar nasal.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Alveolar_nasal.ogg'),
  IpaRecordingCredit('alveolar_tap', 'Alveolar tap.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Alveolar_tap.ogg'),
  IpaRecordingCredit('bilabial_nasal', 'Bilabial nasal.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Bilabial_nasal.ogg'),
  IpaRecordingCredit('close_back_rounded_vowel', 'Close back rounded vowel.ogg', 'Denelson83', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Close_back_rounded_vowel.ogg'),
  IpaRecordingCredit('close_front_unrounded_vowel', 'Close front unrounded vowel.ogg', 'Denelson83', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Close_front_unrounded_vowel.ogg'),
  IpaRecordingCredit('close_mid_front_unrounded_vowel', 'Close-mid front unrounded vowel.ogg', 'Denelson83', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Close-mid_front_unrounded_vowel.ogg'),
  IpaRecordingCredit('glottal_stop', 'Glottal stop.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Glottal_stop.ogg'),
  IpaRecordingCredit('mid_central_vowel', 'Mid-central vowel.ogg', 'Denelson83', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Mid-central_vowel.ogg'),
  IpaRecordingCredit('near_close_near_back_rounded_vowel', 'Near-close near-back rounded vowel.ogg', 'Denelson83', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Near-close_near-back_rounded_vowel.ogg'),
  IpaRecordingCredit('near_close_near_front_unrounded_vowel', 'Near-close near-front unrounded vowel.ogg', 'Denelson83', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Near-close_near-front_unrounded_vowel.ogg'),
  IpaRecordingCredit('near_open_front_unrounded_vowel', 'Near-open front unrounded vowel.ogg', 'Denelson83', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Near-open_front_unrounded_vowel.ogg'),
  IpaRecordingCredit('open_back_rounded_vowel', 'Open back rounded vowel.ogg', 'Denelson83', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Open_back_rounded_vowel.ogg'),
  IpaRecordingCredit('open_back_unrounded_vowel', 'Open back unrounded vowel.ogg', 'Denelson83', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Open_back_unrounded_vowel.ogg'),
  IpaRecordingCredit('open_front_unrounded_vowel', 'Open front unrounded vowel.ogg', 'Denelson83', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Open_front_unrounded_vowel.ogg'),
  IpaRecordingCredit('open_mid_back_rounded_vowel', 'Open-mid back rounded vowel.ogg', 'Denelson83', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Open-mid_back_rounded_vowel.ogg'),
  IpaRecordingCredit('open_mid_back_unrounded_vowel', 'Open-mid back unrounded vowel.ogg', 'Denelson83', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Open-mid_back_unrounded_vowel.ogg'),
  IpaRecordingCredit('open_mid_central_unrounded_vowel', 'Open-mid central unrounded vowel.ogg', 'Denelson83', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Open-mid_central_unrounded_vowel.ogg'),
  IpaRecordingCredit('open_mid_front_unrounded_vowel', 'Open-mid front unrounded vowel.ogg', 'Denelson83', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Open-mid_front_unrounded_vowel.ogg'),
  IpaRecordingCredit('palatal_approximant', 'Palatal approximant.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Palatal_approximant.ogg'),
  IpaRecordingCredit('velar_nasal', 'Velar nasal.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Velar_nasal.ogg'),
  IpaRecordingCredit('voiced_alveolar_plosive', 'Voiced alveolar plosive.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Voiced_alveolar_plosive.ogg'),
  IpaRecordingCredit('voiced_alveolar_sibilant', 'Voiced alveolar sibilant.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Voiced_alveolar_sibilant.ogg'),
  IpaRecordingCredit('voiced_bilabial_plosive', 'Voiced bilabial plosive.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Voiced_bilabial_plosive.ogg'),
  IpaRecordingCredit('voiced_dental_fricative', 'Voiced dental fricative.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Voiced_dental_fricative.ogg'),
  IpaRecordingCredit('voiced_labio_dental_fricative', 'Voiced labio-dental fricative.ogg', 'Nixinova', 'CC0',
      'https://commons.wikimedia.org/wiki/File:Voiced_labio-dental_fricative.ogg'),
  IpaRecordingCredit('voiced_labio_velar_approximant', 'Voiced labio-velar approximant.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Voiced_labio-velar_approximant.ogg'),
  IpaRecordingCredit('voiced_palato_alveolar_affricate', 'Voiced palato-alveolar affricate.ogg', 'Octane (English Wikipedia)', 'Public domain',
      'https://commons.wikimedia.org/wiki/File:Voiced_palato-alveolar_affricate.ogg'),
  IpaRecordingCredit('voiced_palato_alveolar_sibilant', 'Voiced palato-alveolar sibilant.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Voiced_palato-alveolar_sibilant.ogg'),
  IpaRecordingCredit('voiced_velar_plosive_02', 'Voiced velar plosive 02.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Voiced_velar_plosive_02.ogg'),
  IpaRecordingCredit('voiceless_alveolar_plosive', 'Voiceless alveolar plosive.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Voiceless_alveolar_plosive.ogg'),
  IpaRecordingCredit('voiceless_alveolar_sibilant', 'Voiceless alveolar sibilant.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Voiceless_alveolar_sibilant.ogg'),
  IpaRecordingCredit('voiceless_bilabial_plosive', 'Voiceless bilabial plosive.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Voiceless_bilabial_plosive.ogg'),
  IpaRecordingCredit('voiceless_dental_fricative', 'Voiceless dental fricative.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Voiceless_dental_fricative.ogg'),
  IpaRecordingCredit('voiceless_glottal_fricative', 'Voiceless glottal fricative.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Voiceless_glottal_fricative.ogg'),
  IpaRecordingCredit('voiceless_labio_dental_fricative', 'Voiceless labio-dental fricative.ogg', 'Nixinova', 'CC0',
      'https://commons.wikimedia.org/wiki/File:Voiceless_labio-dental_fricative.ogg'),
  IpaRecordingCredit('voiceless_palato_alveolar_affricate', 'Voiceless palato-alveolar affricate.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Voiceless_palato-alveolar_affricate.ogg'),
  IpaRecordingCredit('voiceless_palato_alveolar_sibilant', 'Voiceless palato-alveolar sibilant.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Voiceless_palato-alveolar_sibilant.ogg'),
  IpaRecordingCredit('voiceless_velar_plosive', 'Voiceless velar plosive.ogg', 'Peter Isotalo', 'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Voiceless_velar_plosive.ogg'),
];
