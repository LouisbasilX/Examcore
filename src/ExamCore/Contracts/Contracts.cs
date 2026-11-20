using System;
using System.Collections.Generic;

namespace ExamCore.Contracts;

public record Question(int Id, string Topic, string Text, IReadOnlyList<string> Options, int CorrectIndex);
public record TestModel(int Id, string Name, string Topic, int DurationMinutes, List<int> QuestionIds);
public record ExamResult(string TestName, string StudentName, DateTime TakenAt, int Score, int Total, TimeSpan TimeUsed, bool AutoSubmitted, Dictionary<int, int> StudentAnswers);
public record AppSettings(bool IsDarkMode, string FileLockPassword, string LastStudentName = "", string LastStudentPhone = "");
public record TeacherAccount(string Username, string Password);

public interface IQuestionRepository
{
    IReadOnlyList<Question> LoadQuestions();
    void SaveQuestions(IReadOnlyList<Question> questions);
}

public interface ITestRepository
{
    IReadOnlyList<TestModel> LoadTests();
    void SaveTests(IReadOnlyList<TestModel> tests);
}

public interface IResultRepository
{
    void Save(ExamResult result);
    IReadOnlyList<ExamResult> LoadAll();
}

public interface ISettingsRepository
{
    AppSettings Load();
    void Save(AppSettings settings);
    IReadOnlyList<TeacherAccount> LoadTeachers();
    void SaveTeachers(IReadOnlyList<TeacherAccount> teachers);
}
