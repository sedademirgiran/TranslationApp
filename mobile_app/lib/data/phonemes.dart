/// İngilizcenin sesleri (IPA) ve Türkçe konuşanlar için okunuş ipuçları.
///
/// Semboller İngiliz İngilizcesi yazımına göredir; Free Dictionary'nin (Wiktionary) kullandığı
/// Amerikan yazımları ve yazım farkları [Phoneme.aliases] ile aynı sese bağlanır (ör. oʊ → əʊ, ɹ → r).
/// Örnek kelimelerde köşeli parantez, o sesi veren harfleri gösterir: "[th]ink".
library;

enum PhonemeGroup {
  vowel('Ünlüler'),
  diphthong('İkili ünlüler'),
  consonant('Ünsüzler');

  const PhonemeGroup(this.label);
  final String label;
}

class Phoneme {
  const Phoneme(
    this.symbol,
    this.group, {
    required this.examples,
    required this.hint,
    this.like,
    this.notInTurkish = false,
    this.aliases = const [],
  });

  final String symbol;
  final PhonemeGroup group;

  /// "[th]ink" biçiminde örnek kelimeler; ilki dinletilir.
  final List<String> examples;

  /// Türkçe okunuş ipucu.
  final String hint;

  /// Türkçedeki en yakın ses (varsa): "ş", "ay".
  final String? like;

  /// Türkçede bulunmayan, Türk öğrenicinin en çok zorlandığı sesler.
  final bool notInTurkish;

  /// Aynı sesin başka yazımları (Amerikan yazımı, eski/alternatif semboller).
  final List<String> aliases;

  /// Köşeli parantezler olmadan ilk örnek kelime: "think".
  String get firstExampleWord => plainExample(examples.first);

  /// Sesin kaydı (uygulamaya gömülü MP3); ikili ünlülerde iki ünlü art arda çalınır.
  List<String> get audioAssets => [for (final id in phonemeRecordings[symbol] ?? const <String>[]) recordingAsset(id)];

  /// İkili ünlüler tek kayıtla değil, bileşen ünlülerin art arda çalınmasıyla dinletilir.
  bool get isCombinedRecording => (phonemeRecordings[symbol]?.length ?? 0) > 1;

  static String recordingAsset(String id) => 'assets/ipa/audio/$id.mp3';

  static String plainExample(String example) => example.replaceAll('[', '').replaceAll(']', '');
}

/// Okunuş yazısındaki işaretler (ses değildir).
class IpaMark {
  const IpaMark(this.mark, this.title, this.description);
  final String mark;
  final String title;
  final String description;
}

const ipaMarks = <IpaMark>[
  IpaMark('/ /', 'Okunuş', '/bʊk/ gibi, iki eğik çizgi arasında yazılır.'),
  IpaMark('ˈ', 'Vurgu', 'Bu işaretten sonraki hece vurgulu, daha güçlü okunur: /ˈteɪbəl/ → TEY-bıl.'),
  IpaMark('ˌ', 'Hafif vurgu', 'Uzun kelimelerde ikinci, daha zayıf vurgu: /ˌaɪsˈkriːm/.'),
  IpaMark('ː', 'Uzunluk', 'Önündeki ünlü uzatılarak okunur: /siː/ → "sii".'),
  IpaMark('.', 'Hece sınırı', 'Heceleri ayırır; okunuşu değiştirmez: /ˈvɒl.ə.taɪl/.'),
  IpaMark('( )', 'Düşebilen ses', 'Parantez içindeki ses bazı konuşmacılarda söylenmez: /ˈvɒl.ə.taɪ.(ə)l/.'),
];

/// Her sesin Wikimedia Commons kaydı (dosya adları Commons'taki adlardan türetilmiştir;
/// kaynak, yazar ve lisanslar `assets/ipa/audio/credits.json` içindedir).
///
/// Kayıtlar Uluslararası Fonetik Alfabe tablosu için okunmuş genel seslerdir; İngilizcedeki ses
/// bunlara çok yakındır. Uzun ünlüler (iː, uː…) kısa hâlleriyle aynı kayıttır. İngilizceye özgü
/// ikili ünlülerin tek başına açık lisanslı kaydı bulunmadığı için iki ünlü art arda çalınır.
const phonemeRecordings = <String, List<String>>{
  // Ünlüler
  'iː': ['close_front_unrounded_vowel'],
  'ɪ': ['near_close_near_front_unrounded_vowel'],
  'e': ['open_mid_front_unrounded_vowel'],
  'æ': ['near_open_front_unrounded_vowel'],
  'ʌ': ['open_mid_back_unrounded_vowel'],
  'ɑː': ['open_back_unrounded_vowel'],
  'ɒ': ['open_back_rounded_vowel'],
  'ɔː': ['open_mid_back_rounded_vowel'],
  'ʊ': ['near_close_near_back_rounded_vowel'],
  'uː': ['close_back_rounded_vowel'],
  'ə': ['mid_central_vowel'],
  'ɜː': ['open_mid_central_unrounded_vowel'],
  // İkili ünlüler: başlangıç ünlüsü + bitiş ünlüsü
  'eɪ': ['close_mid_front_unrounded_vowel', 'near_close_near_front_unrounded_vowel'],
  'aɪ': ['open_front_unrounded_vowel', 'near_close_near_front_unrounded_vowel'],
  'ɔɪ': ['open_mid_back_rounded_vowel', 'near_close_near_front_unrounded_vowel'],
  'aʊ': ['open_front_unrounded_vowel', 'near_close_near_back_rounded_vowel'],
  'əʊ': ['mid_central_vowel', 'near_close_near_back_rounded_vowel'],
  'ɪə': ['near_close_near_front_unrounded_vowel', 'mid_central_vowel'],
  'eə': ['open_mid_front_unrounded_vowel', 'mid_central_vowel'],
  'ʊə': ['near_close_near_back_rounded_vowel', 'mid_central_vowel'],
  // Ünsüzler
  'p': ['voiceless_bilabial_plosive'],
  'b': ['voiced_bilabial_plosive'],
  't': ['voiceless_alveolar_plosive'],
  'd': ['voiced_alveolar_plosive'],
  'k': ['voiceless_velar_plosive'],
  'ɡ': ['voiced_velar_plosive_02'],
  'f': ['voiceless_labio_dental_fricative'],
  'v': ['voiced_labio_dental_fricative'],
  'θ': ['voiceless_dental_fricative'],
  'ð': ['voiced_dental_fricative'],
  's': ['voiceless_alveolar_sibilant'],
  'z': ['voiced_alveolar_sibilant'],
  'ʃ': ['voiceless_palato_alveolar_sibilant'],
  'ʒ': ['voiced_palato_alveolar_sibilant'],
  'h': ['voiceless_glottal_fricative'],
  'tʃ': ['voiceless_palato_alveolar_affricate'],
  'dʒ': ['voiced_palato_alveolar_affricate'],
  'm': ['bilabial_nasal'],
  'n': ['alveolar_nasal'],
  'ŋ': ['velar_nasal'],
  'l': ['alveolar_lateral_approximant'],
  'r': ['alveolar_approximant'],
  'w': ['voiced_labio_velar_approximant'],
  'j': ['palatal_approximant'],
  'ɾ': ['alveolar_tap'],
  'ʔ': ['glottal_stop'],
};

const phonemes = <Phoneme>[
  // ---------------- Ünlüler ----------------
  Phoneme('iː', PhonemeGroup.vowel,
      examples: ['s[ee]', 'gr[ee]n', 'p[ea]ce'], like: 'uzun i', aliases: ['i'],
      hint: 'Türkçe "i"nin uzatılmış hâli; dudaklar gülümser gibi yana gerilir.'),
  Phoneme('ɪ', PhonemeGroup.vowel,
      examples: ['s[i]t', 'sh[i]p', 'b[i]g'], notInTurkish: true, aliases: ['ᵻ', 'ɨ'],
      hint: 'Kısa ve gevşek "i"; Türkçe "i"den biraz "e"ye kayar. ship (gemi) ile sheep (koyun) arasındaki fark budur.'),
  Phoneme('e', PhonemeGroup.vowel,
      examples: ['b[e]d', '[e]gg', 'h[ea]d'], like: 'e', aliases: ['ɛ'],
      hint: 'Türkçe "e" gibi okunur.'),
  Phoneme('æ', PhonemeGroup.vowel,
      examples: ['c[a]t', 'b[a]d', 'h[a]nd'], notInTurkish: true,
      hint: 'Ağız "a" der gibi geniş açılır ama "e" söylenir; "a" ile "e" arası. bad ile bed farklı okunur.'),
  Phoneme('ʌ', PhonemeGroup.vowel,
      examples: ['c[u]p', 'l[o]ve', 'b[u]s'], like: 'kısa a',
      hint: 'Kısa ve gevşek bir "a"; ağız az açılır. Yazımda çoğu zaman "u" ya da "o"dur.'),
  Phoneme('ɑː', PhonemeGroup.vowel,
      examples: ['f[a]ther', 'c[ar]', 'p[ar]k'], like: 'uzun a', aliases: ['ɑ', 'a'],
      hint: 'Ağzın arkasından gelen uzun, geniş "a".'),
  Phoneme('ɒ', PhonemeGroup.vowel,
      examples: ['h[o]t', 'd[o]g', 'st[o]p'], like: 'kısa o',
      hint: 'Kısa "o", dudaklar az yuvarlanır. Amerikan İngilizcesinde "a"ya yakın (ɑ) okunur.'),
  Phoneme('ɔː', PhonemeGroup.vowel,
      examples: ['s[aw]', 'd[oor]', 't[al]k'], like: 'uzun o', aliases: ['ɔ'],
      hint: 'Dudaklar yuvarlanmış, uzun "o".'),
  Phoneme('ʊ', PhonemeGroup.vowel,
      examples: ['b[oo]k', 'p[u]t', 'f[u]ll'], notInTurkish: true,
      hint: 'Kısa ve gevşek "u"; dudaklar az yuvarlanır. full (dolu) ile fool (aptal) arasındaki fark budur.'),
  Phoneme('uː', PhonemeGroup.vowel,
      examples: ['bl[ue]', 'f[oo]d', 'y[ou]'], like: 'uzun u', aliases: ['u'],
      hint: 'Dudaklar öne uzatılmış, uzun "u".'),
  Phoneme('ə', PhonemeGroup.vowel,
      examples: ['[a]bout', 'sof[a]', 'teach[er]'], notInTurkish: true, aliases: ['ɐ', 'ɚ'],
      hint: 'Vurgusuz hecelerdeki kısa, belirsiz ses: "ı" ile "a" arası. İngilizcenin en sık sesidir (schwa); '
          'yazımda herhangi bir ünlü olabilir.'),
  Phoneme('ɜː', PhonemeGroup.vowel,
      examples: ['b[ir]d', 'l[ear]n', 'w[or]k'], notInTurkish: true, aliases: ['ɝ', 'ɜ'],
      hint: '"ö"ye yakın ama dudaklar yuvarlanmaz, uzatılır. Amerikan İngilizcesinde sonunda "r" duyulur.'),

  // ---------------- İkili ünlüler ----------------
  Phoneme('eɪ', PhonemeGroup.diphthong,
      examples: ['d[ay]', 'r[ai]n', 'n[a]me'], like: 'ey',
      hint: '"e"den "i"ye kayılır; Türkçe "ey" gibi.'),
  Phoneme('aɪ', PhonemeGroup.diphthong,
      examples: ['m[y]', 't[i]me', 'n[igh]t'], like: 'ay',
      hint: '"a"dan "i"ye kayılır; Türkçe "ay" gibi.'),
  Phoneme('ɔɪ', PhonemeGroup.diphthong,
      examples: ['b[oy]', 'c[oi]n', 'n[oi]se'], like: 'oy',
      hint: '"o"dan "i"ye kayılır; Türkçe "oy" gibi.'),
  Phoneme('aʊ', PhonemeGroup.diphthong,
      examples: ['n[ow]', 'h[ou]se', 'd[ow]n'], like: 'au',
      hint: '"a"dan "u"ya kayılır; "av" değil "au" gibi.'),
  Phoneme('əʊ', PhonemeGroup.diphthong,
      examples: ['g[o]', 'h[o]me', 'sn[ow]'], like: 'ou', aliases: ['oʊ', 'o'],
      hint: 'Belirsiz "ə"dan "u"ya kayılır; tek bir "o" değildir. Amerikan yazımı: oʊ.'),
  Phoneme('ɪə', PhonemeGroup.diphthong,
      examples: ['n[ear]', 'h[ere]', 'id[ea]'], like: 'iı', aliases: ['ɪɚ'],
      hint: '"i"den belirsiz "ə"ya kayılır: "niı".'),
  Phoneme('eə', PhonemeGroup.diphthong,
      examples: ['h[air]', 'th[ere]', 'c[are]'], like: 'uzun e', aliases: ['ɛə', 'ɛː', 'eː', 'ɛɚ', 'eɚ'],
      hint: 'Uzatılmış "e", sonunda hafif bir "ə": "hee(ı)".'),
  Phoneme('ʊə', PhonemeGroup.diphthong,
      examples: ['t[our]', 'p[ure]', 'c[ure]'], like: 'uı', aliases: ['ʊɚ'],
      hint: '"u"dan belirsiz "ə"ya kayılır. Birçok konuşmacı bunun yerine uzun "o" (ɔː) söyler.'),

  // ---------------- Ünsüzler ----------------
  Phoneme('p', PhonemeGroup.consonant,
      examples: ['[p]en', 'ha[pp]y'], like: 'p',
      hint: 'Türkçe "p"; vurgulu hece başında hafif bir nefesle (püf) söylenir.'),
  Phoneme('b', PhonemeGroup.consonant, examples: ['[b]ad', 'ca[b]'], like: 'b', hint: 'Türkçe "b" gibi.'),
  Phoneme('t', PhonemeGroup.consonant,
      examples: ['[t]ea', 'be[tt]er'], like: 't',
      hint: 'Dil ucu üst diş etinin hemen arkasına değer (Türkçede dişe yakındır); vurgulu hece başında nefesle söylenir.'),
  Phoneme('d', PhonemeGroup.consonant,
      examples: ['[d]og', 'ba[d]'], like: 'd', hint: 'Türkçe "d" gibi; dil ucu üst diş etinin hemen arkasına değer.'),
  Phoneme('k', PhonemeGroup.consonant,
      examples: ['[c]at', '[k]ey', 'ba[ck]'], like: 'k',
      hint: 'Türkçe "k"; vurgulu hece başında nefesle söylenir.'),
  Phoneme('ɡ', PhonemeGroup.consonant,
      examples: ['[g]o', 'ba[g]'], like: 'g', aliases: ['g'], hint: 'Türkçe "g" gibi.'),
  Phoneme('f', PhonemeGroup.consonant, examples: ['[f]ish', 'lau[gh]'], like: 'f', hint: 'Türkçe "f" gibi.'),
  Phoneme('v', PhonemeGroup.consonant,
      examples: ['[v]ery', 'lo[v]e'], like: 'v',
      hint: 'Alt dudak üst dişlere değer; Türkçe "v" gibi. w ile karıştırılmamalıdır.'),
  Phoneme('θ', PhonemeGroup.consonant,
      examples: ['[th]ink', 'ba[th]', '[th]ree'], notInTurkish: true,
      hint: 'Dil ucu üst dişlerin arasına konur ve "s" der gibi üflenir. "t" ya da "s" değildir: '
          'three (üç) ile tree (ağaç) farklıdır.'),
  Phoneme('ð', PhonemeGroup.consonant,
      examples: ['[th]is', 'mo[th]er', '[th]e'], notInTurkish: true,
      hint: 'θ ile aynı yerde, ses telleri titreşerek: dil dişlerin arasındayken "z" der gibi. "d" ya da "z" değildir.'),
  Phoneme('s', PhonemeGroup.consonant, examples: ['[s]un', '[c]ity'], like: 's', hint: 'Türkçe "s" gibi.'),
  Phoneme('z', PhonemeGroup.consonant,
      examples: ['[z]oo', 'i[s]', 'rose[s]'], like: 'z', hint: 'Türkçe "z" gibi; yazımda çoğu zaman "s"dir.'),
  Phoneme('ʃ', PhonemeGroup.consonant,
      examples: ['[sh]e', 'wi[sh]', 'na[t]ion'], like: 'ş', hint: 'Türkçe "ş".'),
  Phoneme('ʒ', PhonemeGroup.consonant,
      examples: ['vi[s]ion', 'mea[s]ure'], like: 'j', hint: 'Türkçe "j" (jeton, garaj).'),
  Phoneme('h', PhonemeGroup.consonant,
      examples: ['[h]at', '[wh]o'], like: 'h', hint: 'Hafif bir nefes; Türkçe "h"den daha yumuşaktır.'),
  Phoneme('tʃ', PhonemeGroup.consonant,
      examples: ['[ch]air', 'ma[tch]'], like: 'ç', hint: 'Türkçe "ç".'),
  Phoneme('dʒ', PhonemeGroup.consonant,
      examples: ['[j]am', 'a[g]e', 'e[dg]e'], like: 'c', hint: 'Türkçe "c" (cam, ceviz).'),
  Phoneme('m', PhonemeGroup.consonant, examples: ['[m]an', 'ti[m]e'], like: 'm', hint: 'Türkçe "m" gibi.'),
  Phoneme('n', PhonemeGroup.consonant, examples: ['[n]o', 'su[n]'], like: 'n', hint: 'Türkçe "n" gibi.'),
  Phoneme('ŋ', PhonemeGroup.consonant,
      examples: ['si[ng]', 'lo[ng]', 'thi[n]k'], notInTurkish: true,
      hint: 'Dilin arkası damağa değerek genizden söylenir; sonunda "g" duyulmaz. sing: "sin" + genizden kapanış.'),
  Phoneme('l', PhonemeGroup.consonant,
      examples: ['[l]eg', 'ba[ll]'], like: 'l', aliases: ['ɫ'],
      hint: 'Kelime başında ince "l"; kelime sonunda ve ünsüzden önce kalın "l" (Türkçe "bal"daki gibi).'),
  Phoneme('r', PhonemeGroup.consonant,
      examples: ['[r]ed', 've[r]y', '[wr]ite'], notInTurkish: true, aliases: ['ɹ', 'ɻ'],
      hint: 'Dil hiçbir yere değmez, ucu hafifçe geriye kıvrılır; Türkçe "r" gibi titretilmez. '
          'İngiliz İngilizcesinde ünlüden sonra (car, door) genellikle söylenmez.'),
  Phoneme('w', PhonemeGroup.consonant,
      examples: ['[w]e', '[w]ater', '[wh]at'], notInTurkish: true, aliases: ['ʍ'],
      hint: 'Dudaklar "u" der gibi yuvarlanıp hemen açılır; dişler dudağa değmez. "v" değildir: west ile vest farklıdır.'),
  Phoneme('j', PhonemeGroup.consonant,
      examples: ['[y]es', '[y]ou', 'm[u]sic'], like: 'y',
      hint: 'Türkçe "y". Dikkat: IPA\'daki j harfi "c" değil, "y" sesidir.'),
  Phoneme('ɾ', PhonemeGroup.consonant,
      examples: ['wa[t]er', 'ci[t]y', 'be[tt]er'], like: 'tek r',
      hint: 'Amerikan İngilizcesinde iki ünlü arasındaki t ve d: dil damağa bir kez hızla dokunur, Türkçe tek "r"ye benzer.'),
  Phoneme('ʔ', PhonemeGroup.consonant,
      examples: ['uh-oh', 'bu[tt]on'],
      hint: 'Gırtlakta kısa bir kesinti ("uh-oh" ortasındaki duraklama). Bazı söyleyişlerde "t" yerine gelir.'),
];
