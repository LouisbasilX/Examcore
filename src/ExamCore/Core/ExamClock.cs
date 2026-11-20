using System;
namespace ExamCore.Core;
public sealed class ExamClock
{
    private readonly DateTimeOffset _start;
    private readonly TimeSpan _limit;
    public ExamClock(TimeSpan limit) { _limit = limit; _start = DateTimeOffset.UtcNow; }
    public TimeSpan Remaining => IsExpired ? TimeSpan.Zero : _limit - (DateTimeOffset.UtcNow - _start);
    public TimeSpan Elapsed => DateTimeOffset.UtcNow - _start;
    public bool IsExpired => Elapsed >= _limit;
}
