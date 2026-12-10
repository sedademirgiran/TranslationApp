namespace DictionaryApi.Domain;

/// <summary>
/// Günün kelimesi takvimi: zamanlanmış iş yok, sıra tarihten hesaplanır.
/// sıra = (bugün − başlangıç tarihi).Gün % kelime sayısı
/// Gün boyunca aynı kelime gelir, liste bitince başa dönülür.
/// </summary>
public static class DailyWordSchedule
{
    public static readonly DateOnly StartDate = new(2026, 1, 1);

    public static int IndexFor(DateOnly today, int count)
    {
        ArgumentOutOfRangeException.ThrowIfNegativeOrZero(count);
        var days = today.DayNumber - StartDate.DayNumber;
        return ((days % count) + count) % count;
    }
}
