namespace DictionaryApi.Infrastructure.Persistence;

/// <summary>
/// Günün kelimesi listesi: 365 orta seviye (B1–C1) İngilizce kelime.
/// Proje kapsamında hazırlandı; her kelimenin Free Dictionary API'de tanımı,
/// IPA okunuşu ve ses dosyası bulunduğu tek tek kontrol edildi.
/// Sıra karıştırılmıştır; dizideki konum <see cref="Domain.Entities.DailyWord.OrderNo"/> olur.
/// </summary>
public static class DailyWordSeed
{
    public static readonly string[] Words =
    [
        "eventually", "mystery", "enthusiasm", "symbol", "spontaneous", "generous", "participate", "mutual",
        "tremendous", "majority", "extraordinary", "obtain", "attempt", "select", "secure", "manage",
        "bargain", "expose", "crisis", "previous", "logical", "defeat", "trend", "investigate",
        "absorb", "negotiate", "tendency", "attract", "objective", "aware", "blame", "limit",
        "clever", "advocate", "delay", "deserve", "breathe", "wonder", "challenge", "interpret",
        "ordinary", "grateful", "implement", "barrier", "accurate", "specific", "polite", "alert",
        "recognize", "conclude", "conscious", "narrow", "frustrate", "suggest", "inspire", "hostile",
        "measure", "passion", "convince", "expand", "confident", "transform", "protect", "reduce",
        "noble", "expect", "debate", "furious", "remote", "panic", "calm", "despite",
        "collapse", "potential", "depend", "ultimate", "realize", "manipulate", "thorough", "dramatic",
        "perform", "typical", "reveal", "acquire", "consider", "resist", "rural", "escape",
        "obscure", "decade", "decline", "whisper", "universal", "establish", "support", "champion",
        "significant", "zeal", "mild", "blend", "emotion", "qualify", "overcome", "compare",
        "unique", "brief", "witness", "bitter", "monitor", "consequence", "innocent", "propose",
        "sensitive", "notice", "obligation", "prejudice", "evaluate", "deny", "sustain", "precious",
        "obvious", "victim", "assess", "critical", "explore", "appeal", "inevitable", "venture",
        "amazing", "superior", "splendid", "comfort", "method", "yield", "immediate", "consistent",
        "mission", "occur", "patient", "benefit", "remedy", "vague", "divide", "handle",
        "doubt", "pretend", "persuade", "solid", "assign", "legend", "strengthen", "diverse",
        "bother", "capable", "offend", "independent", "prosper", "decent", "suspect", "aggressive",
        "confirm", "agree", "cheerful", "keen", "approach", "curious", "ambitious", "compromise",
        "abandon", "argue", "involve", "attitude", "dedicate", "inform", "recover", "brave",
        "influence", "prevent", "accelerate", "prohibit", "familiar", "betray", "trust", "merit",
        "remarkable", "surround", "interrupt", "defend", "commit", "volunteer", "observe", "progress",
        "rescue", "stubborn", "efficient", "maintain", "tolerate", "knowledge", "phenomenon", "eliminate",
        "afford", "cautious", "behave", "wander", "eager", "borrow", "encourage", "spare",
        "faith", "courage", "reward", "massive", "sincere", "adventure", "appreciate", "damage",
        "pursue", "occasion", "honest", "survive", "settle", "rival", "guilty", "nevertheless",
        "uncertain", "supply", "protest", "character", "burden", "severe", "devote", "evidence",
        "admire", "surface", "original", "apparent", "triumph", "gesture", "ancient", "deliver",
        "feature", "bold", "popular", "sympathy", "improve", "belief", "versatile", "leisure",
        "fragile", "require", "imagine", "balance", "puzzle", "environment", "alter", "variety",
        "wealth", "destroy", "complain", "crucial", "combine", "include", "reflect", "struggle",
        "illustrate", "journey", "weird", "proof", "boost", "celebrate", "proceed", "facilitate",
        "tense", "proud", "classic", "obstacle", "exhausted", "oppose", "schedule", "desire",
        "relief", "forbid", "arrange", "perceive", "robust", "insist", "restore", "ability",
        "embrace", "recommend", "horizon", "custom", "imply", "careful", "resource", "harmony",
        "habit", "routine", "quarrel", "solution", "assist", "talent", "advantage", "intend",
        "risk", "fundamental", "excellent", "elegant", "resolve", "wisdom", "encounter", "community",
        "radical", "instance", "modify", "terrible", "owe", "clarify", "preserve", "reluctant",
        "succeed", "justify", "frequent", "climate", "attach", "develop", "common", "anxious",
        "gorgeous", "tradition", "pride", "identify", "rare", "pleasant", "seek", "anticipate",
        "determine", "profound", "particular", "vast", "numerous", "acknowledge", "equal", "casual",
        "willing", "provide", "chaos", "exaggerate", "scheme", "conflict", "adopt", "represent",
        "constant", "convenient", "peculiar", "shelter", "essential", "urgent", "valid", "consume",
        "reasonable", "liberty", "temporary", "estimate", "ignore",
    ];
}