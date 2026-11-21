using System;
using System.Drawing;
using System.Linq;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class StudentHistoryView : UserControl
{
    private readonly IResultRepository _resultRepo;
    private readonly ITestRepository _testRepo;
    private readonly IQuestionRepository _questionRepo;
    private readonly string _studentName;
    private readonly FlowLayoutPanel _flow;

    public StudentHistoryView(IResultRepository resultRepo, ITestRepository testRepo, IQuestionRepository questionRepo, string studentName)
    {
        _resultRepo = resultRepo;
        _testRepo = testRepo;
        _questionRepo = questionRepo;
        _studentName = studentName;
        
        Dock = DockStyle.Fill;
        BackColor = Theme.BgMain;

        var headerPanel = new Panel { Dock = DockStyle.Top, Height = 80, BackColor = Theme.BgMain };
        headerPanel.Controls.Add(new Label { Text = "My Past Results", Font = Theme.TitleFont, ForeColor = Theme.TextMain, AutoSize = true, Location = new Point(0, 20) });

        var contentPanel = new Panel { Dock = DockStyle.Fill, BackColor = Theme.BgMain };
        _flow = new FlowLayoutPanel { Dock = DockStyle.Fill, AutoScroll = true, BackColor = Theme.BgMain, Padding = new Padding(0, 10, 0, 0) };
        contentPanel.Controls.Add(_flow);

        Controls.Add(contentPanel);
        Controls.Add(headerPanel);

        RenderHistory();
    }

    private void RenderHistory()
    {
        _flow.Controls.Clear();
        var results = _resultRepo.LoadAll().Where(r => r.StudentName == _studentName).OrderByDescending(r => r.TakenAt).ToList();

        if (results.Count == 0)
        {
            _flow.Controls.Add(new Label { Text = "You haven't taken any tests yet.", ForeColor = Theme.TextMuted, AutoSize = true, Margin = new Padding(10) });
            return;
        }

        foreach (var r in results)
        {
            var card = new Panel { Width = 420, Height = 200, BackColor = Theme.BgCard, Margin = new Padding(10), Padding = new Padding(15) };
            
            card.Controls.Add(new Label { Text = r.TestName, Font = new Font("Segoe UI", 14f, FontStyle.Bold), ForeColor = Theme.Accent, AutoSize = false, Size = new Size(370, 30), Location = new Point(15, 15) });
            card.Controls.Add(new Label { Text = $"Date: {r.TakenAt:g}\nScore: {r.Score} / {r.Total}\nTime Used: {r.TimeUsed:mm\\:ss}", Font = Theme.BodyFont, ForeColor = Theme.TextMain, AutoSize = false, Size = new Size(370, 70), Location = new Point(15, 60) });
            
            var reviewBtn = new Button { Text = "🔍 Review Test", Location = new Point(15, 135) };
            Theme.StylePrimaryButton(reviewBtn);
            reviewBtn.Click += (_, _) => ReviewTest(r);
            
            card.Controls.Add(reviewBtn);
            _flow.Controls.Add(card);
        }
    }

    private void ReviewTest(ExamResult result)
    {
        var test = _testRepo.LoadTests().FirstOrDefault(t => t.Name == result.TestName);
        if (test == null)
        {
            MessageBox.Show("The original test definition no longer exists.", "Error");
            return;
        }

        var allQuestions = _questionRepo.LoadQuestions();
        var testQuestions = allQuestions.Where(q => test.QuestionIds != null && test.QuestionIds.Contains(q.Id)).ToList();

        using var reviewForm = new QuizForm(result.StudentName, test, testQuestions, result.StudentAnswers);
        reviewForm.ShowDialog();
    }
}
