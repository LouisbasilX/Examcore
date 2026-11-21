using System;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class QuestionBankView : UserControl
{
    private readonly IQuestionRepository _repo;
    private readonly FlowLayoutPanel _flow;
    private List<Question> _allQuestions;

    public QuestionBankView(IQuestionRepository repo)
    {
        _repo = repo;
        Dock = DockStyle.Fill;
        BackColor = Theme.BgMain;

        // 1. Create the Flow panel FIRST (so it fills remaining space)
        _flow = new FlowLayoutPanel { Dock = DockStyle.Fill, AutoScroll = true, BackColor = Theme.BgMain, Padding = new Padding(0, 10, 0, 0) };
        Controls.Add(_flow);

        // 2. Create the Top Panel SECOND
        var topPanel = new Panel { Dock = DockStyle.Top, Height = 80, BackColor = Theme.BgMain };
        
        // Title (Docked Left by default)
        var titleLbl = new Label { Text = "Question Bank", Font = Theme.TitleFont, ForeColor = Theme.TextMain, AutoSize = true, Location = new Point(0, 20) };
        topPanel.Controls.Add(titleLbl);

        // Search & Button Panel (Docked Right to prevent overlap)
        var rightPanel = new FlowLayoutPanel 
        { 
            Dock = DockStyle.Right, 
            Width = 450, // Wide enough for both search and button
            FlowDirection = FlowDirection.LeftToRight, 
            WrapContents = false,
            Padding = new Padding(0, 20, 0, 0)
        };

        var searchBox = new TextBox { Width = 220, Font = Theme.BodyFont, PlaceholderText = "Search questions...", Margin = new Padding(0, 8, 10, 0) };
        searchBox.TextChanged += (_, _) => Filter(searchBox.Text);
        rightPanel.Controls.Add(searchBox);

        var addBtn = new Button { Text = "+ Add Question" };
        Theme.StylePrimaryButton(addBtn);
        addBtn.Click += (_, _) => AddQuestion();
        rightPanel.Controls.Add(addBtn);

        topPanel.Controls.Add(rightPanel);
        Controls.Add(topPanel);

        _allQuestions = _repo.LoadQuestions().Where(q => q != null).ToList();
        RenderCards(_allQuestions);
    }

    private void Filter(string term)
    {
        var filtered = string.IsNullOrWhiteSpace(term) ? _allQuestions : _allQuestions.Where(q => (q.Text?.Contains(term, StringComparison.OrdinalIgnoreCase) ?? false) || (q.Topic?.Contains(term, StringComparison.OrdinalIgnoreCase) ?? false)).ToList();
        RenderCards(filtered);
    }

    private void RenderCards(List<Question> questions)
    {
        _flow.Controls.Clear();
        if (questions.Count == 0)
        {
            _flow.Controls.Add(new Label { Text = "No questions found.", ForeColor = Theme.TextMuted, AutoSize = true, Margin = new Padding(10) });
            return;
        }

        foreach (var q in questions)
        {
            var card = new Panel { Width = 380, Height = 190, BackColor = Theme.BgCard, Margin = new Padding(10), Padding = new Padding(15) };
            
            string topic = string.IsNullOrWhiteSpace(q.Topic) ? "GENERAL" : q.Topic.ToUpper();
            string text = string.IsNullOrWhiteSpace(q.Text) ? "(No question text)" : q.Text;
            string correct = (q.Options != null && q.CorrectIndex >= 0 && q.CorrectIndex < q.Options.Count) 
                ? $"Correct: {q.Options[q.CorrectIndex]}" 
                : "Correct: (Invalid Data)";

            card.Controls.Add(new Label { Text = topic, Font = new Font("Segoe UI", 8f, FontStyle.Bold), ForeColor = Theme.Accent, AutoSize = true, Location = new Point(15, 15) });
            card.Controls.Add(new Label { Text = text, Font = new Font("Segoe UI", 11f, FontStyle.Bold), ForeColor = Theme.TextMain, AutoSize = false, Size = new Size(320, 60), Location = new Point(15, 35) });
            card.Controls.Add(new Label { Text = correct, Font = Theme.BodyFont, ForeColor = Theme.TextMuted, AutoSize = true, Location = new Point(15, 115) });

            // Delete Button
            var delBtn = new Button { Text = "🗑️ Delete", Location = new Point(250, 135) };
            Theme.StylePrimaryButton(delBtn);
            delBtn.BackColor = Color.IndianRed;
            delBtn.ForeColor = Color.White;
            delBtn.Click += (_, _) => DeleteQuestion(q);
            card.Controls.Add(delBtn);

            _flow.Controls.Add(card);
        }
    }

    private void AddQuestion()
    {
        using var editor = new QuestionEditorForm();
        if (editor.ShowDialog() == DialogResult.OK && editor.Result != null)
        {
            int nextId = _allQuestions.Count > 0 ? _allQuestions.Max(q => q.Id) + 1 : 1;
            var newQ = editor.Result with { Id = nextId };
            _allQuestions.Add(newQ);
            _repo.SaveQuestions(_allQuestions);
            RenderCards(_allQuestions);
        }
    }

    private void DeleteQuestion(Question q)
    {
        if (MessageBox.Show("Delete this question?", "Confirm", MessageBoxButtons.YesNo) == DialogResult.Yes)
        {
            _allQuestions.RemoveAll(x => x.Id == q.Id);
            _repo.SaveQuestions(_allQuestions);
            RenderCards(_allQuestions);
        }
    }
}
