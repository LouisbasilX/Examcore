using System;
using System.Collections.Generic;
using System.Linq;
using ExamCore.Contracts;
namespace ExamCore.Core;
public sealed class GradingService
{
    public ExamResult Grade(string testName, string studentName, IReadOnlyList<Question> questions, IReadOnlyDictionary<int, int> answers, TimeSpan timeUsed, bool autoSubmitted)
    {
        int score = questions.Count(q => answers.TryGetValue(q.Id, out var a) && a == q.CorrectIndex);
        return new ExamResult(testName, studentName, DateTime.Now, score, questions.Count, timeUsed, autoSubmitted, new Dictionary<int, int>(answers));
    }
}
