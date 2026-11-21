using System;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;
using System.Windows.Forms;
using ExamCore.Contracts;
using ExamCore.Core;

namespace ExamCore.Screens;

public class QuizForm : Form
{
    public ExamResult? Result { get; private set; }

    private readonly TestModel _test;
    private readonly IReadOnlyList<Question> _questions;
    private readonly string _studentName;
    private readonly Dictionary<int, int> _answers;
    private readonly bool _isReview;
    private bool _isSubmitting = false; // FIX: Guard flag to prevent multiple modals
    
    private readonly ExamClock? _clock;
    private readonly System.Windows.Forms.Timer? _uiTimer;
    
    private int _currentIndex = 0;

    private readonly Label? _timerLbl;
    private readonly Label _progressLbl;
    private readonly Label _questionLbl;
    private readonly FlowLayoutPanel _optionsPanel;
    private readonly Button _prevBtn;
    private readonly Button _nextBtn;
    private readonly Button _submitBtn;

    // Constructor for taking the test
    public QuizForm(string studentName, TestModel test, IReadOnlyList<Question> questions)
    {
        _studentName = studentName;
        _test = test;
        _questions = questions;
        _answers = new Dictionary<int, int>();
        _isReview = false;
        _clock = new ExamClock(TimeSpan.FromMinutes(test.DurationMinutes));
        
        Text = $"Exam: {test.Name}";
        
        var table = new TableLayoutPanel { Dock = DockStyle.Fill, RowCount = 3, ColumnCount = 1, BackColor = Theme.BgMain };
        table.RowStyles.Add(new RowStyle(SizeType.Absolute, 60f));
        table.RowStyles.Add(new RowStyle(SizeType.Percent, 100f));
        table.RowStyles.Add(new RowStyle(SizeType.Absolute, 80f));
        
        var headerPanel = new Panel { Dock = DockStyle.Fill, BackColor = Theme.BgMain, Padding = new Padding(20, 0, 20, 0) };
        _progressLbl = new Label { Dock = DockStyle.Left, Font = Theme.HeaderFont, ForeColor = Theme.TextMain, TextAlign = ContentAlignment.MiddleLeft, Width = 300 };
        _timerLbl = new Label { Dock = DockStyle.Right, Font = new Font("Consolas", 24f, FontStyle.Bold), ForeColor = Theme.Accent, TextAlign = ContentAlignment.MiddleRight, Width = 180, Padding = new Padding(0, 0, 20, 0) };
        headerPanel.Controls.Add(_progressLbl);
        headerPanel.Controls.Add(_timerLbl);
        table.Controls.Add(headerPanel, 0, 0);

        var contentPanel = new Panel { Dock = DockStyle.Fill, Padding = new Padding(50, 10, 50, 10) };
        _questionLbl = new Label { Dock = DockStyle.Top, Font = new Font("Segoe UI", 18f, FontStyle.Bold), ForeColor = Theme.TextMain, Height = 100 };
        _optionsPanel = new FlowLayoutPanel { Dock = DockStyle.Fill, FlowDirection = FlowDirection.TopDown, WrapContents = false, AutoScroll = true };
        contentPanel.Controls.Add(_optionsPanel);
        contentPanel.Controls.Add(_questionLbl);
        table.Controls.Add(contentPanel, 0, 1);

        var footerPanel = new FlowLayoutPanel { Dock = DockStyle.Fill, FlowDirection = FlowDirection.LeftToRight, Padding = new Padding(50, 20, 50, 20) };
        _prevBtn = new Button { Text = "◀ Previous", Width = 150, Margin = new Padding(0, 0, 10, 0) };
        _nextBtn = new Button { Text = "Next ▶", Width = 150, Margin = new Padding(0, 0, 10, 0) };
        _submitBtn = new Button { Text = "Submit Test", Width = 150 };
        Theme.StylePrimaryButton(_prevBtn);
        Theme.StylePrimaryButton(_nextBtn);
        Theme.StylePrimaryButton(_submitBtn);
        footerPanel.Controls.AddRange(new Control[] { _prevBtn, _nextBtn, _submitBtn });
        table.Controls.Add(footerPanel, 0, 2);

        Controls.Add(table);

        _prevBtn.Click += (_, _) => { SaveAnswer(); if (_currentIndex > 0) { _currentIndex--; Render(); } };
        _nextBtn.Click += (_, _) => { SaveAnswer(); if (_currentIndex < _questions.Count - 1) { _currentIndex++; Render(); } };
        _submitBtn.Click += (_, _) => Submit(false);

        _uiTimer = new System.Windows.Forms.Timer { Interval = 500 };
        _uiTimer.Tick += (_, _) => TickTimer();

        Load += (_, _) => { Render(); _uiTimer.Start(); };
    }

    // Constructor for reviewing a test
    public QuizForm(string studentName, TestModel test, IReadOnlyList<Question> questions, Dictionary<int, int> studentAnswers)
    {
        _studentName = studentName;
        _test = test;
        _questions = questions;
        _answers = studentAnswers;
        _isReview = true;
        _isSubmitting = true; // No timer for review

        Text = $"Review: {test.Name}";
        WindowState = FormWindowState.Maximized;
        FormBorderStyle = FormBorderStyle.Sizable;

        var table = new TableLayoutPanel { Dock = DockStyle.Fill, RowCount = 3, ColumnCount = 1, BackColor = Theme.BgMain };
        table.RowStyles.Add(new RowStyle(SizeType.Absolute, 60f));
        table.RowStyles.Add(new RowStyle(SizeType.Percent, 100f));
        table.RowStyles.Add(new RowStyle(SizeType.Absolute, 80f));

        var headerPanel = new Panel { Dock = DockStyle.Fill, BackColor = Theme.BgMain };
        _progressLbl = new Label { Dock = DockStyle.Left, Font = Theme.HeaderFont, ForeColor = Theme.TextMain, TextAlign = ContentAlignment.MiddleLeft, Width = 300 };
        var titleLbl = new Label { Dock = DockStyle.Right, Font = Theme.HeaderFont, ForeColor = Theme.Accent, Text = "REVIEW MODE", TextAlign = ContentAlignment.MiddleRight, Width = 200 };
        headerPanel.Controls.Add(_progressLbl);
        headerPanel.Controls.Add(titleLbl);
        table.Controls.Add(headerPanel, 0, 0);

        var contentPanel = new Panel { Dock = DockStyle.Fill, Padding = new Padding(50, 10, 50, 10) };
        _questionLbl = new Label { Dock = DockStyle.Top, Font = new Font("Segoe UI", 18f, FontStyle.Bold), ForeColor = Theme.TextMain, Height = 100 };
        _optionsPanel = new FlowLayoutPanel { Dock = DockStyle.Fill, FlowDirection = FlowDirection.TopDown, WrapContents = false, AutoScroll = true };
        contentPanel.Controls.Add(_optionsPanel);
        contentPanel.Controls.Add(_questionLbl);
        table.Controls.Add(contentPanel, 0, 1);

        var footerPanel = new FlowLayoutPanel { Dock = DockStyle.Fill, FlowDirection = FlowDirection.LeftToRight, Padding = new Padding(50, 20, 50, 20) };
        _prevBtn = new Button { Text = "◀ Previous", Width = 150, Margin = new Padding(0, 0, 10, 0) };
        _nextBtn = new Button { Text = "Next ▶", Width = 150, Margin = new Padding(0, 0, 10, 0) };
        _submitBtn = new Button { Text = "Close Review", Width = 150 };
        Theme.StylePrimaryButton(_prevBtn);
        Theme.StylePrimaryButton(_nextBtn);
        Theme.StylePrimaryButton(_submitBtn);
        footerPanel.Controls.AddRange(new Control[] { _prevBtn, _nextBtn, _submitBtn });
        table.Controls.Add(footerPanel, 0, 2);
        Controls.Add(table);

        _prevBtn.Click += (_, _) => { if (_currentIndex > 0) { _currentIndex--; Render(); } };
        _nextBtn.Click += (_, _) => { if (_currentIndex < _questions.Count - 1) { _currentIndex++; Render(); } };
        _submitBtn.Click += (_, _) => Close();

        Load += (_, _) => Render();
    }

    private void TickTimer()
    {
        if (_isReview || _clock == null || _timerLbl == null) return;
        
        _timerLbl.Text = _clock.Remaining.ToString(@"mm\:ss");
        
        // FIX: Stop the timer immediately and only trigger submit if we aren't already submitting
        if (_clock.IsExpired && !_isSubmitting)
        {
            _uiTimer?.Stop();
            Submit(true);
        }
    }

    private void Render()
    {
        if (_currentIndex >= _questions.Count) return;
        var q = _questions[_currentIndex];
        _progressLbl.Text = $"Question {_currentIndex + 1} of {_questions.Count}";
        _questionLbl.Text = q.Text;

        _optionsPanel.Controls.Clear();
        for (int i = 0; i < q.Options.Count; i++)
        {
            var rb = new RadioButton
            {
                Text = q.Options[i],
                Font = new Font("Segoe UI", 14f),
                ForeColor = Theme.TextMain,
                AutoSize = true,
                Padding = new Padding(10),
                Tag = i,
                Enabled = !_isReview
            };

            bool isCorrect = (i == q.CorrectIndex);
            bool isChosen = _answers.TryGetValue(q.Id, out var selected) && selected == i;

            if (_isReview)
            {
                if (isCorrect) { rb.ForeColor = Color.LightGreen; rb.Text += "  (Correct)"; }
                else if (isChosen) { rb.ForeColor = Color.IndianRed; rb.Text += "  (Your Answer)"; }
            }
            else
            {
                rb.Checked = isChosen;
            }

            _optionsPanel.Controls.Add(rb);
        }

        _prevBtn.Enabled = _currentIndex > 0;
        _nextBtn.Enabled = _currentIndex < _questions.Count - 1;
    }

    private void SaveAnswer()
    {
        if (_isReview) return;
        var q = _questions[_currentIndex];
        var selected = _optionsPanel.Controls.OfType<RadioButton>().FirstOrDefault(r => r.Checked);
        if (selected != null && selected.Tag is int tagIndex) _answers[q.Id] = tagIndex;
    }

    private void Submit(bool auto)
    {
        // FIX: Prevents multiple submits if the button is clicked or timer double-fires
        if (_isReview || _isSubmitting) return; 
        
        _isSubmitting = true;
        _uiTimer?.Stop();

        if (!auto)
        {
            if (MessageBox.Show("Are you sure you want to submit your test?", "Confirm", MessageBoxButtons.YesNo) != DialogResult.Yes)
            {
                _isSubmitting = false; // Reset if they change their mind
                if (!_clock!.IsExpired) _uiTimer?.Start();
                return;
            }
        }
        else
        {
            MessageBox.Show("Time is up! Your test has been auto-submitted.", "Time Expired");
        }

        SaveAnswer();
        
        Result = new GradingService().Grade(_test.Name, _studentName, _questions, _answers, _clock!.Elapsed, auto);
        DialogResult = DialogResult.OK;
        Close();
    }
}
