using System;
using System.Drawing;
using System.Linq;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class StudentTestsView : UserControl
{
    private readonly ITestRepository _testRepo;
    private readonly IQuestionRepository _questionRepo;
    private readonly IResultRepository _resultRepo;
    private readonly string _studentName;
    private readonly FlowLayoutPanel _flow;

    public StudentTestsView(ITestRepository testRepo, IQuestionRepository questionRepo, IResultRepository resultRepo, string studentName)
    {
        _testRepo = testRepo;
        _questionRepo = questionRepo;
        _resultRepo = resultRepo;
        _studentName = studentName;
        
        Dock = DockStyle.Fill;
        BackColor = Theme.BgMain;

        var headerPanel = new Panel { Dock = DockStyle.Top, Height = 80, BackColor = Theme.BgMain };
        headerPanel.Controls.Add(new Label { Text = "Available Tests", Font = Theme.TitleFont, ForeColor = Theme.TextMain, AutoSize = true, Location = new Point(0, 20) });

        var contentPanel = new Panel { Dock = DockStyle.Fill, BackColor = Theme.BgMain };
        _flow = new FlowLayoutPanel { Dock = DockStyle.Fill, AutoScroll = true, BackColor = Theme.BgMain, Padding = new Padding(0, 10, 0, 0) };
        contentPanel.Controls.Add(_flow);

        Controls.Add(contentPanel);
        Controls.Add(headerPanel);

        RenderTests();
    }

    private void RenderTests()
    {
        _flow.Controls.Clear();
        var tests = _testRepo.LoadTests();

        if (tests.Count == 0)
        {
            _flow.Controls.Add(new Label { Text = "No tests available right now.", ForeColor = Theme.TextMuted, AutoSize = true, Margin = new Padding(10) });
            return;
        }

        foreach (var t in tests)
        {
            var card = new Panel { Width = 380, Height = 190, BackColor = Theme.BgCard, Margin = new Padding(10), Padding = new Padding(15) };
            
            card.Controls.Add(new Label { Text = t.Name, Font = new Font("Segoe UI", 14f, FontStyle.Bold), ForeColor = Theme.Accent, AutoSize = false, Size = new Size(320, 30), Location = new Point(15, 15) });
            card.Controls.Add(new Label { Text = $"Topic: {t.Topic}\nTime: {t.DurationMinutes} mins", Font = Theme.BodyFont, ForeColor = Theme.TextMuted, AutoSize = false, Size = new Size(320, 50), Location = new Point(15, 60) });
            
            var startBtn = new Button { Text = "▶️ Start Test", Location = new Point(15, 120) };
            Theme.StylePrimaryButton(startBtn);
            startBtn.Click += (_, _) => StartTest(t);
            
            card.Controls.Add(startBtn);
            _flow.Controls.Add(card);
        }
    }

    private void StartTest(TestModel test)
    {
        var allQuestions = _questionRepo.LoadQuestions();
        var testQuestions = allQuestions.Where(q => test.QuestionIds != null && test.QuestionIds.Contains(q.Id)).ToList();

        if (testQuestions.Count == 0)
        {
            MessageBox.Show("This test has no valid questions attached.", "Error");
            return;
        }

        using var quizForm = new QuizForm(_studentName, test, testQuestions);
        if (quizForm.ShowDialog() == DialogResult.OK && quizForm.Result != null)
        {
            _resultRepo.Save(quizForm.Result);
            MessageBox.Show($"Test Complete!\n\nScore: {quizForm.Result.Score} / {quizForm.Result.Total}\nTime Used: {quizForm.Result.TimeUsed:mm\\:ss}", "Results");
            
            // AUTO-OPEN REVIEW
            using var reviewForm = new QuizForm(_studentName, test, testQuestions, quizForm.Result.StudentAnswers);
            reviewForm.ShowDialog();
        }
    }
}
