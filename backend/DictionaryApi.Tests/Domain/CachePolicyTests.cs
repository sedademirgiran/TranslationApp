using DictionaryApi.Domain;

namespace DictionaryApi.Tests.Domain;

public class CachePolicyTests
{
    private static readonly DateTime Now = new(2026, 6, 1, 12, 0, 0, DateTimeKind.Utc);

    [Fact]
    public void RecentEntry_IsFresh() => Assert.True(CachePolicy.IsFresh(Now.AddDays(-29), Now));

    [Fact]
    public void EntryOlderThan30Days_IsStale() => Assert.False(CachePolicy.IsFresh(Now.AddDays(-30), Now));
}

public class DailyWordScheduleTests
{
    [Fact]
    public void StartDate_IsFirstWord() => Assert.Equal(0, DailyWordSchedule.IndexFor(DailyWordSchedule.StartDate, 365));

    [Fact]
    public void NextDay_IsNextWord() =>
        Assert.Equal(1, DailyWordSchedule.IndexFor(DailyWordSchedule.StartDate.AddDays(1), 365));

    [Fact]
    public void AfterListEnds_WrapsToStart() =>
        Assert.Equal(0, DailyWordSchedule.IndexFor(DailyWordSchedule.StartDate.AddDays(365), 365));

    [Fact]
    public void DateBeforeStart_StaysInRange()
    {
        var index = DailyWordSchedule.IndexFor(DailyWordSchedule.StartDate.AddDays(-1), 365);
        Assert.Equal(364, index);
    }

    [Fact]
    public void SameDay_SameWord()
    {
        var day = new DateOnly(2026, 12, 7);
        Assert.Equal(DailyWordSchedule.IndexFor(day, 365), DailyWordSchedule.IndexFor(day, 365));
    }
}
