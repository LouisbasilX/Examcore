using System;
using System.Drawing;
using System.Linq;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class StudentHistoryView : UserControl
{
    public StudentHistoryView(IResultRepository resultRepo, ITestRepository testRepo, IQuestionRepository questionRepo, string studentName)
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
            Text = "My Results",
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
            Padding = new Padding(20, 10, 20, 20)
        };
        mainLayout.Controls.Add(flow, 0, 1);

        var results = resultRepo.LoadAll().Where(r => r.StudentName == studentName).OrderByDescending(r => r.TakenAt).ToList();
        
        if (results.Count == 0)
        {
            flow.Controls.Add(new Label { Text = "You haven't taken any tests yet.", ForeColor = Theme.TextMuted, AutoSize = true, Margin = new Padding(10) });
            return;
        }

        foreach (var r in results)
        {
            var card = new Panel { Width = 420, Height = 240, BackColor = Theme.BgCard, Margin = new Padding(10), Padding = new Padding(20) };
            
            card.Controls.Add(new Label { Text = r.TestName, Font = new Font("Segoe UI", 14f, FontStyle.Bold), ForeColor = Theme.Accent, AutoSize = false, Size = new Size(380, 30), Location = new Point(20, 20) });
            
            string details = "Date: " + r.TakenAt.ToString("g") + Environment.NewLine + 
                             "Score: " + r.Score + " / " + r.Total + Environment.NewLine + 
                             "Time Used: " + r.TimeUsed.ToString(@"mm\:ss");
            card.Controls.Add(new Label { Text = details, Font = Theme.BodyFont, ForeColor = Theme.TextMain, AutoSize = false, Size = new Size(380, 90), Location = new Point(20, 60) });
            
            var reviewBtn = new Button { Text = "🔍 Review Test", Location = new Point(20, 165) };
            Theme.StylePrimaryButton(reviewBtn);
            
            reviewBtn.Click += (_, _) =>
            {
                var test = testRepo.LoadTests().FirstOrDefault(t => t.Name == r.TestName);
                if (test == null) { MessageBox.Show("Original test not found."); return; }
                
                var allQuestions = questionRepo.LoadQuestions();
                var testQuestions = allQuestions.Where(q => test.QuestionIds != null && test.QuestionIds.Contains(q.Id)).ToList();
                
                using var reviewForm = new QuizForm(r.StudentName, test, testQuestions, r.StudentAnswers);
                reviewForm.ShowDialog();
            };
            
            card.Controls.Add(reviewBtn);
            flow.Controls.Add(card);
        }
    }
}
