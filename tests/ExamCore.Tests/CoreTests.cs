using System; using System.Collections.Generic; using ExamCore.Contracts; using ExamCore.Core; using Xunit;
namespace ExamCore.Tests;
public class GradingServiceTests {
    [Fact] public void AllCorrect_ScoresFull() { var a = new Dictionary<int, int> { [1] = 0 }; var r = new GradingService().Grade("T", "A", new[] { new Question(1, "T", "Q", new[]{"a"}, 0) }, a, TimeSpan.Zero, false); Assert.Equal(1, r.Score); }
}