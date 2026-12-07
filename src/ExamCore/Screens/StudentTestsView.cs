using System;
using System.Drawing;
using System.Linq;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class StudentTestsView : UserControl
{
    public StudentTestsView(ITestRepository testRepo, IQuestionRepository questionRepo, IResultRepository resultRepo, string studentName)
    {
        Dock = DockStyle.Fill;
        BackColor = Theme.BgMain;

        // Use TableLayoutPanel to physically separate the header from the cards
        var mainLayout = new TableLayoutPanel
        {
            Dock = DockStyle.Fill,
            ColumnCount = 1,
            RowCount = 2,
            BackColor = Theme.BgMain
        };
        mainLayout.RowStyles.Add(new RowStyle(SizeType.Absolute, 80f)); // Header Row
        mainLayout.RowStyles.Add(new RowStyle(SizeType.Percent, 100f)); // Cards Row
        Controls.Add(mainLayout);

        // 1. Header
        var titleLbl = new Label
        {
            Text = "Available Tests",
            Font = Theme.TitleFont,
            ForeColor = Theme.TextMain,
            Dock = DockStyle.Fill,
            TextAlign = ContentAlignment.MiddleLeft,
            Padding = new Padding(30, 0, 0, 0)
        };
        mainLayout.Controls.Add(titleLbl, 0, 0);

        // 2. Cards Area
        var flow = new FlowLayoutPanel
        {
            Dock = DockStyle.Fill,
            AutoScroll = true,
            BackColor = Theme.BgMain,
            Padding = new Padding(20, 10, 20, 20) // Prevents cards from touching edges
        };
        mainLayout.Controls.Add(flow, 0, 1);

        var tests = testRepo.LoadTests();
        if (tests.Count == 0)
        {
            flow.Controls.Add(new Label { Text = "No tests available.", ForeColor = Theme.TextMuted, AutoSize = true, Margin = new Padding(10) });
            return;
        }

        foreach (var t in tests)
        {
            var card = new Panel { Width = 380, Height = 200, BackColor = Theme.BgCard, Margin = new Padding(10), Padding = new Padding(20) };
            
            card.Controls.Add(new Label { Text = t.Name, Font = new Font("Segoe UI", 14f, FontStyle.Bold), ForeColor = Theme.Accent, AutoSize = false, Size = new Size(340, 30), Location = new Point(20, 20) });
            
            string details = "Topic: " + t.Topic + Environment.NewLine + "Time: " + t.DurationMinutes + " mins";
            card.Controls.Add(new Label { Text = details, Font = Theme.BodyFont, ForeColor = Theme.TextMuted, AutoSize = false, Size = new Size(340, 60), Location = new Point(20, 60) });
            
            var startBtn = new Button { Text = "▶️ Start Test", Location = new Point(20, 140) };
            Theme.StylePrimaryButton(startBtn);
            
            startBtn.Click += (_, _) =>
            {
                var allQuestions = questionRepo.LoadQuestions();
                var testQuestions = allQuestions.Where(q => t.QuestionIds != null && t.QuestionIds.Contains(q.Id)).ToList();
                
                if (testQuestions.Count == 0) { MessageBox.Show("Test has no questions."); return; }
                
                using var quizForm = new QuizForm(studentName, t, testQuestions);
                if (quizForm.ShowDialog() == DialogResult.OK && quizForm.Result != null)
                {
                    resultRepo.Save(quizForm.Result);
                    MessageBox.Show($"Score: {quizForm.Result.Score}/{quizForm.Result.Total}");
                    using var review = new QuizForm(studentName, t, testQuestions, quizForm.Result.StudentAnswers);
                    review.ShowDialog();
                }
            };
            
            card.Controls.Add(startBtn);
            flow.Controls.Add(card);
        }
    }
}
