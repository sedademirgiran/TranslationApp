using DictionaryApi.Application.Abstractions;
using DictionaryApi.Application.Common;
using DictionaryApi.Application.Dtos;
using DictionaryApi.Domain;

namespace DictionaryApi.Application.Services;

public interface IDailyWordService
{
    Task<ServiceResult<WordDetailDto>> GetTodayAsync(CancellationToken ct = default);
}

/// <summary>Günün kelimesi: sıra <see cref="DailyWordSchedule"/> ile tarihten hesaplanır.</summary>
public sealed class DailyWordService(IDailyWordRepository words, IWordLookupService lookup, TimeProvider clock)
    : IDailyWordService
{
    public async Task<ServiceResult<WordDetailDto>> GetTodayAsync(CancellationToken ct = default)
    {
        var count = await words.CountAsync(ct);
        if (count == 0) return ServiceResult<WordDetailDto>.Fail(ResultStatus.NotFound, "Günün kelimesi listesi boş");

        var today = DateOnly.FromDateTime(clock.GetLocalNow().DateTime);
        var word = await words.GetWordAsync(DailyWordSchedule.IndexFor(today, count), ct);
        if (word is null) return ServiceResult<WordDetailDto>.Fail(ResultStatus.NotFound, "Günün kelimesi bulunamadı");

        // Kartın görünmesi geçmişe yazılmaz; kullanıcı detayı açınca arama ayrıca yapılır.
        return await lookup.LookupAsync(word, Languages.English, Languages.Turkish, recordHistory: false, ct);
    }
}
