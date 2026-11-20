using System;
using System.Collections.Generic;
using ExamCore.Contracts;
using ExamCore.Core;
using Xunit;

namespace ExamCore.Tests;

public class GradingServiceTests
{
    private static readonly IReadOnlyList<Question> Sample = new[]
    {
        new Question(1, "Topic", "Q1", new[] { "a", "b", "c", "d" }, 0),
        new Question(2, "Topic", "Q2", new[] { "a", "b", "c", "d" }, 1)
    };

    [Fact]
    public void AllCorrect_ScoresFull()
    {
        var a = new Dictionary<int, int> { [1] = 0, [2] = 1 };
        var r = new GradingService().Grade("Test", "A", Sample, a, TimeSpan.FromMinutes(1), false);
        Assert.Equal(2, r.Score);
    }

    [Fact]
    public void Unanswered_Zero()
    {
        var r = new GradingService().Grade("Test", "A", Sample, new Dictionary<int, int>(), TimeSpan.FromMinutes(1), false);
        Assert.Equal(0, r.Score);
    }
}

public class ExamClockTests
{
    [Fact]
    public void ExpiresAfterLimit()
    {
        var clock = new ExamClock(TimeSpan.FromMilliseconds(50));
        Assert.False(clock.IsExpired);
        System.Threading.Thread.Sleep(100);
        Assert.True(clock.IsExpired);
        Assert.Equal(TimeSpan.Zero, clock.Remaining);
    }
}
