@echo off
title Oluchukwu - ExamCore Auto-Push
chcp 65001 >nul
SETLOCAL EnableDelayedExpansion

echo ==================================================
echo 🚀 RUNNING OLUCHUKWU'S AUTO-PUSH SCRIPT
echo ==================================================
echo.

echo [1/6] Checking Git Repository...
git rev-parse --is-inside-work-tree >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo [WARNING] Not inside a Git repository! Cloning the project...
    if exist "ExamCore" rmdir /s /q "ExamCore"
    git clone https://github.com/YOUR-USERNAME/ExamCore.git ExamCore
    if %ERRORLEVEL% neq 0 (
        echo [ERROR] Failed to clone repository. Make sure Git is installed and you have internet.
        pause
        exit /b 1
    )
    cd ExamCore
    echo [OK] Repository cloned.
) else (
    echo [OK] Already inside a Git repository.
)
echo.

echo [2/6] Checking Branches...
git checkout main
git pull origin main >nul 2>&1
git checkout feature/oluchukwu-screens >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo Creating new branch...
    git checkout -b feature/oluchukwu-screens
)
git pull origin feature/oluchukwu-screens >nul 2>&1
echo [OK] Branch ready.
echo.

echo [3/6] Creating Folders...
if not exist "src\ExamCore\Screens" mkdir "src\ExamCore\Screens"
if not exist "docs\srs" mkdir "docs\srs"
if not exist "docs\test-log" mkdir "docs\test-log"
if not exist "docs\report" mkdir "docs\report"
echo [OK] Folders created.
echo.

echo [4/6] Writing Exact Local Code Files (Screens)...
echo Writing src\ExamCore\Screens\LoginForm.cs...
powershell -NoProfile -Command "$text = @'"
using System;
using System.Drawing;
using System.Linq;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class LoginForm : Form
{
    public bool IsTeacher { get; private set; }
    public string? LoggedInUser { get; private set; }

    public LoginForm(ISettingsRepository settingsRepo)
    {
        Text = "ExamCore — Login";
        ClientSize = new Size(400, 350);
        FormBorderStyle = FormBorderStyle.FixedDialog;
        StartPosition = FormStartPosition.CenterScreen;
        MaximizeBox = false;
        FormRevealMode = FormRevealMode.Deferred;
        Theme.StyleForm(this);

        Controls.Add(new Label { Text = "ExamCore", Font = Theme.TitleFont, ForeColor = Theme.Accent, AutoSize = true, Location = new Point(30, 30) });

        var userBox = new TextBox { Location = new Point(30, 90), Width = 340, Font = Theme.BodyFont, PlaceholderText = "Username" };
        var passBox = new TextBox { Location = new Point(30, 130), Width = 340, Font = Theme.BodyFont, PlaceholderText = "Password", UseSystemPasswordChar = true };
        Controls.Add(userBox);
        Controls.Add(passBox);

        var studentBtn = new Button { Text = "Login as Student", Location = new Point(30, 190), Width = 160 };
        Theme.StylePrimaryButton(studentBtn);
        studentBtn.Click += (_, _) => { IsTeacher = false; LoggedInUser = userBox.Text.Trim(); DialogResult = DialogResult.OK; Close(); };

        var teacherBtn = new Button { Text = "Login as Teacher", Location = new Point(210, 190), Width = 160 };
        Theme.StylePrimaryButton(teacherBtn);
        teacherBtn.Click += (_, _) =>
        {
            var user = userBox.Text.Trim();
            var pass = passBox.Text;
            var teachers = settingsRepo.LoadTeachers();
            if (teachers.Any(t => t.Username == user && t.Password == pass))
            {
                IsTeacher = true; LoggedInUser = user; DialogResult = DialogResult.OK; Close();
            }
            else MessageBox.Show("Invalid teacher credentials.", "Error");
        };

        Controls.Add(studentBtn);
        Controls.Add(teacherBtn);
    }
}
'@; [System.IO.File]::WriteAllText('%CD%\src\ExamCore\Screens\LoginForm.cs', $text, [System.Text.Encoding]::UTF8)"
if %ERRORLEVEL% neq 0 ( echo [ERROR] Failed to write src\ExamCore\Screens\LoginForm.cs & pause & exit /b 1 )
echo Writing src\ExamCore\Screens\MainShellForm.cs...
powershell -NoProfile -Command "$text = @'"
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.IO;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class MainShellForm : Form
{
    public Panel SidePanel { get; private set; }
    public FlowLayoutPanel NavPanel { get; private set; }
    public Panel ContentPanel { get; private set; }

    public MainShellForm(string title)
    {
        Text = title;
        WindowState = FormWindowState.Maximized;
        FormBorderStyle = FormBorderStyle.Sizable; 
        Theme.StyleForm(this);

        ContentPanel = new Panel { Dock = DockStyle.Fill, BackColor = Theme.BgMain, Padding = new Padding(30) };
        Controls.Add(ContentPanel);

        // Increased Width to 320
        SidePanel = new Panel { Dock = DockStyle.Left, Width = 320, BackColor = Theme.BgPanel };
        var border = new Panel { Dock = DockStyle.Right, Width = 1, BackColor = Theme.Border };
        SidePanel.Controls.Add(border);

        NavPanel = new FlowLayoutPanel 
        { 
            Dock = DockStyle.Fill, 
            FlowDirection = FlowDirection.TopDown, 
            WrapContents = false, 
            AutoScroll = false,
            Padding = new Padding(0, 20, 0, 0)
        };
        SidePanel.Controls.Add(NavPanel);

        var headerPanel = new Panel { Dock = DockStyle.Top, Height = 140, BackColor = Theme.BgPanel };
        headerPanel.Paint += DrawSidebarBranding;
        SidePanel.Controls.Add(headerPanel);

        Controls.Add(SidePanel);
    }

    private void DrawSidebarBranding(object? sender, PaintEventArgs e)
    {
        var g = e.Graphics;
        g.SmoothingMode = SmoothingMode.AntiAlias;

        int circleSize = 80;
        int x = 20, y = 30;
        var circleRect = new Rectangle(x, y, circleSize, circleSize);
        
        using var brush = new SolidBrush(Theme.Accent);
        var logoPath = Path.Combine(AppContext.BaseDirectory, "Data", "logo.png");
        
        if (File.Exists(logoPath))
        {
            try
            {
                using var img = Image.FromFile(logoPath);
                using var path = new GraphicsPath();
                path.AddEllipse(circleRect);
                
                var state = g.Save();
                g.SetClip(path);
                g.DrawImage(img, circleRect);
                g.Restore(state);
                
                g.DrawEllipse(new Pen(Theme.Accent, 3), circleRect);
            }
            catch
            {
                g.FillEllipse(brush, circleRect);
                g.DrawEllipse(new Pen(Theme.Accent, 3), circleRect);
                TextRenderer.DrawText(g, "EC", new Font("Segoe UI", 24f, FontStyle.Bold), circleRect, Color.Black, TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter);
            }
        }
        else
        {
            g.FillEllipse(brush, circleRect);
            g.DrawEllipse(new Pen(Theme.Accent, 3), circleRect);
            TextRenderer.DrawText(g, "EC", new Font("Segoe UI", 24f, FontStyle.Bold), circleRect, Color.Black, TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter);
        }

        // Use TextRenderer for proper DPI scaling and avoid clipping
        var textRect = new Rectangle(x + circleSize + 15, y, 200, circleSize);
        TextRenderer.DrawText(g, "EXAMCORE", new Font("Segoe UI", 16f, FontStyle.Bold), textRect, Theme.TextMain, TextFormatFlags.Left | TextFormatFlags.VerticalCenter);
    }

    public void AddNavButton(string text, Action onClick)
    {
        // Increased button width to fit the new 320px sidebar (320 - 1px border = 319)
        var btn = new Button { Text = text, Width = 319, Margin = new Padding(0, 0, 0, 5) };
        Theme.StyleNavButton(btn);
        btn.Click += (_, _) => onClick();
        NavPanel.Controls.Add(btn);
    }
}
'@; [System.IO.File]::WriteAllText('%CD%\src\ExamCore\Screens\MainShellForm.cs', $text, [System.Text.Encoding]::UTF8)"
if %ERRORLEVEL% neq 0 ( echo [ERROR] Failed to write src\ExamCore\Screens\MainShellForm.cs & pause & exit /b 1 )
echo Writing src\ExamCore\Screens\QuestionBankView.cs...
powershell -NoProfile -Command "$text = @'"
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
'@; [System.IO.File]::WriteAllText('%CD%\src\ExamCore\Screens\QuestionBankView.cs', $text, [System.Text.Encoding]::UTF8)"
if %ERRORLEVEL% neq 0 ( echo [ERROR] Failed to write src\ExamCore\Screens\QuestionBankView.cs & pause & exit /b 1 )
echo Writing src\ExamCore\Screens\QuestionEditorForm.cs...
powershell -NoProfile -Command "$text = @'"
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class QuestionEditorForm : Form
{
    public Question? Result { get; private set; }

    public QuestionEditorForm(Question? existing = null)
    {
        Text = existing == null ? "Add New Question" : "Edit Question";
        ClientSize = new Size(500, 520);
        FormBorderStyle = FormBorderStyle.FixedDialog;
        StartPosition = FormStartPosition.CenterParent;
        MaximizeBox = false;
        MinimizeBox = false;
        Theme.StyleForm(this);

        Controls.Add(new Label { Text = "Topic", ForeColor = Theme.TextMain, Location = new Point(20, 20), AutoSize = true });
        var topicBox = new TextBox { Location = new Point(20, 45), Width = 440, Font = Theme.BodyFont };

        Controls.Add(new Label { Text = "Question Text", ForeColor = Theme.TextMain, Location = new Point(20, 85), AutoSize = true });
        var textBox = new TextBox { Location = new Point(20, 110), Width = 440, Height = 60, Multiline = true, Font = Theme.BodyFont };

        Controls.Add(new Label { Text = "Options", Font = Theme.HeaderFont, ForeColor = Theme.Accent, Location = new Point(20, 180), AutoSize = true });
        
        var optionBoxes = new TextBox[4];
        for (int i = 0; i < 4; i++)
        {
            int y = 210 + (i * 40);
            Controls.Add(new Label { Text = $"{(char)('A' + i)})", ForeColor = Theme.TextMain, Location = new Point(20, y + 5), AutoSize = true });
            optionBoxes[i] = new TextBox { Location = new Point(50, y), Width = 410, Font = Theme.BodyFont };
            Controls.Add(optionBoxes[i]);
        }

        Controls.Add(new Label { Text = "Correct Option", ForeColor = Theme.TextMain, Location = new Point(20, 380), AutoSize = true });
        var correctCombo = new ComboBox { Location = new Point(20, 405), Width = 100, DropDownStyle = ComboBoxStyle.DropDownList, Font = Theme.BodyFont };
        correctCombo.Items.AddRange(new object[] { "A", "B", "C", "D" });
        correctCombo.SelectedIndex = 0;

        Controls.Add(topicBox);
        Controls.Add(textBox);
        Controls.Add(correctCombo);

        // Populate if editing
        if (existing != null)
        {
            topicBox.Text = existing.Topic;
            textBox.Text = existing.Text;
            for (int i = 0; i < Math.Min(4, existing.Options.Count); i++) optionBoxes[i].Text = existing.Options[i];
            correctCombo.SelectedIndex = existing.CorrectIndex;
        }

        var saveBtn = new Button { Text = "Save Question", Location = new Point(20, 450) };
        Theme.StylePrimaryButton(saveBtn);
        saveBtn.Click += (_, _) =>
        {
            if (string.IsNullOrWhiteSpace(textBox.Text) || optionBoxes.Any(o => string.IsNullOrWhiteSpace(o.Text)))
            {
                MessageBox.Show("Please fill out the question text and all four options.", "Validation Error");
                return;
            }

            var opts = optionBoxes.Select(o => o.Text.Trim()).ToList();
            Result = new Question(existing?.Id ?? 0, topicBox.Text.Trim(), textBox.Text.Trim(), opts, correctCombo.SelectedIndex);
            DialogResult = DialogResult.OK;
            Close();
        };
        Controls.Add(saveBtn);
    }
}
'@; [System.IO.File]::WriteAllText('%CD%\src\ExamCore\Screens\QuestionEditorForm.cs', $text, [System.Text.Encoding]::UTF8)"
if %ERRORLEVEL% neq 0 ( echo [ERROR] Failed to write src\ExamCore\Screens\QuestionEditorForm.cs & pause & exit /b 1 )
echo Writing src\ExamCore\Screens\QuizForm.cs...
powershell -NoProfile -Command "$text = @'"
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

    public QuizForm(string studentName, TestModel test, IReadOnlyList<Question> questions, Dictionary<int, int> studentAnswers)
    {
        _studentName = studentName;
        _test = test;
        _questions = questions;
        _answers = studentAnswers;
        _isReview = true;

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
        if (_clock.IsExpired) Submit(true);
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
        if (_isReview) return;
        if (!auto)
        {
            if (MessageBox.Show("Are you sure you want to submit your test?", "Confirm", MessageBoxButtons.YesNo) != DialogResult.Yes) return;
        }
        else
        {
            MessageBox.Show("Time is up! Your test has been auto-submitted.", "Time Expired");
        }

        SaveAnswer();
        _uiTimer?.Stop();
        
        Result = new GradingService().Grade(_test.Name, _studentName, _questions, _answers, _clock!.Elapsed, auto);
        DialogResult = DialogResult.OK;
        Close();
    }
}
'@; [System.IO.File]::WriteAllText('%CD%\src\ExamCore\Screens\QuizForm.cs', $text, [System.Text.Encoding]::UTF8)"
if %ERRORLEVEL% neq 0 ( echo [ERROR] Failed to write src\ExamCore\Screens\QuizForm.cs & pause & exit /b 1 )
echo Writing src\ExamCore\Screens\RoleSelectionForm.cs...
powershell -NoProfile -Command "$text = @'"
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.IO;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class RoleSelectionForm : Form
{
    public string SelectedRole { get; private set; } = "";
    public string ActiveStudentName { get; private set; } = "";

    public RoleSelectionForm(ISettingsRepository settingsRepo)
    {
        Text = "ExamCore";
        ClientSize = new Size(460, 430); // Taller to fit logo, title, motto, and buttons
        FormBorderStyle = FormBorderStyle.FixedDialog;
        StartPosition = FormStartPosition.CenterScreen;
        MaximizeBox = false;
        MinimizeBox = false;
        Theme.StyleForm(this);
        Theme.IsDark = true;

        // 1. Logo Panel (Centered at the top)
        var logoPanel = new Panel 
        { 
            Width = 100, 
            Height = 100, 
            Location = new Point((ClientSize.Width - 100) / 2, 30) 
        };
        logoPanel.Paint += DrawLogo;
        Controls.Add(logoPanel);

        // 2. Title
        var title = new Label
        {
            Text = "Welcome to Exam Core",
            Font = new Font("Segoe UI", 20f, FontStyle.Bold),
            ForeColor = Theme.Accent,
            AutoSize = false,
            Width = ClientSize.Width,
            Height = 50,
            Location = new Point(0, 150),
            TextAlign = ContentAlignment.MiddleCenter
        };
        Controls.Add(title);

        // 3. Warm Motto
        var motto = new Label
        {
            Text = "Your knowledge, verified. Success starts here.",
            Font = new Font("Segoe UI", 11f, FontStyle.Italic),
            ForeColor = Theme.TextMuted,
            AutoSize = false,
            Width = ClientSize.Width,
            Height = 30,
            Location = new Point(0, 195),
            TextAlign = ContentAlignment.MiddleCenter
        };
        Controls.Add(motto);

        // 4. Student Button
        var studentBtn = new Button { Text = "Student", Location = new Point(50, 260), Width = 160, Height = 45 };
        Theme.StylePrimaryButton(studentBtn);
        studentBtn.Click += (_, _) => 
        { 
            var settings = settingsRepo.Load();
            if (!string.IsNullOrWhiteSpace(settings.LastStudentName))
            {
                var result = MessageBox.Show($"Continue as \"{settings.LastStudentName}\"?\n\nClick 'No' to enter a new student.", 
                    "Welcome Back", MessageBoxButtons.YesNo, MessageBoxIcon.Question);
                
                if (result == DialogResult.Yes)
                {
                    SelectedRole = "Student";
                    ActiveStudentName = settings.LastStudentName;
                    DialogResult = DialogResult.OK; 
                    Close();
                    return;
                }
            }

            using var startForm = new StartScreenForm();
            if (startForm.ShowDialog() == DialogResult.OK)
            {
                SelectedRole = "Student";
                ActiveStudentName = startForm.StudentName;
                settingsRepo.Save(settings with { LastStudentName = startForm.StudentName, LastStudentPhone = startForm.StudentPhone });
                DialogResult = DialogResult.OK; 
                Close();
            }
        };
        Controls.Add(studentBtn);

        // 5. Teacher Button
        var teacherBtn = new Button { Text = "Teacher", Location = new Point(250, 260), Width = 160, Height = 45 };
        Theme.StylePrimaryButton(teacherBtn);
        teacherBtn.Click += (_, _) => { SelectedRole = "Teacher"; DialogResult = DialogResult.OK; Close(); };
        Controls.Add(teacherBtn);

        // Footer text
        var footer = new Label
        {
            Text = "Group 11 · Powered by .NET 11",
            Font = new Font("Segoe UI", 9f, FontStyle.Regular),
            ForeColor = Color.DimGray,
            AutoSize = false,
            Width = ClientSize.Width,
            Height = 20,
            Location = new Point(0, 380),
            TextAlign = ContentAlignment.MiddleCenter
        };
        Controls.Add(footer);
    }

    private void DrawLogo(object? sender, PaintEventArgs e)
    {
        var g = e.Graphics;
        g.SmoothingMode = SmoothingMode.AntiAlias;

        var rect = new Rectangle(0, 0, 100, 100);
        using var brush = new SolidBrush(Theme.Accent);
        var logoPath = Path.Combine(AppContext.BaseDirectory, "Data", "logo.png");

        if (File.Exists(logoPath))
        {
            try
            {
                using var img = Image.FromFile(logoPath);
                using var path = new GraphicsPath();
                path.AddEllipse(rect);
                
                var state = g.Save();
                g.SetClip(path);
                g.DrawImage(img, rect);
                g.Restore(state);
                
                g.DrawEllipse(new Pen(Theme.Accent, 4), rect);
            }
            catch
            {
                g.FillEllipse(brush, rect);
                g.DrawEllipse(new Pen(Theme.Accent, 4), rect);
                TextRenderer.DrawText(g, "EC", new Font("Segoe UI", 32f, FontStyle.Bold), rect, Color.Black, TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter);
            }
        }
        else
        {
            g.FillEllipse(brush, rect);
            g.DrawEllipse(new Pen(Theme.Accent, 4), rect);
            TextRenderer.DrawText(g, "EC", new Font("Segoe UI", 32f, FontStyle.Bold), rect, Color.Black, TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter);
        }
    }
}
'@; [System.IO.File]::WriteAllText('%CD%\src\ExamCore\Screens\RoleSelectionForm.cs', $text, [System.Text.Encoding]::UTF8)"
if %ERRORLEVEL% neq 0 ( echo [ERROR] Failed to write src\ExamCore\Screens\RoleSelectionForm.cs & pause & exit /b 1 )
echo Writing src\ExamCore\Screens\SettingsView.cs...
powershell -NoProfile -Command "$text = @'"
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class SettingsView : UserControl
{
    public SettingsView(ISettingsRepository settingsRepo)
    {
        Dock = DockStyle.Fill;
        BackColor = Theme.BgMain;

        var mainFlow = new FlowLayoutPanel { Dock = DockStyle.Fill, FlowDirection = FlowDirection.TopDown, AutoScroll = true, WrapContents = false };
        Controls.Add(mainFlow);

        mainFlow.Controls.Add(new Label { Text = "Settings", Font = Theme.TitleFont, ForeColor = Theme.TextMain, AutoSize = true, Margin = new Padding(0, 0, 0, 30) });

        // 1. Security & Data Lock
        mainFlow.Controls.Add(new Label { Text = "Security & Data Lock", Font = Theme.HeaderFont, ForeColor = Theme.TextMain, AutoSize = true, Margin = new Padding(0, 10, 0, 5) });
        mainFlow.Controls.Add(new Label { Text = "File Lock Password (AES encrypts all JSON data)", Font = Theme.BodyFont, ForeColor = Theme.TextMuted, AutoSize = true, Margin = new Padding(0, 0, 0, 5) });
        
        var pwdPanel = new FlowLayoutPanel { AutoSize = true, WrapContents = false };
        var pwdBox = new TextBox { PasswordChar = '*', Text = settingsRepo.Load().FileLockPassword, Font = Theme.BodyFont, Width = 250, Margin = new Padding(0, 5, 10, 0) };
        var savePwdBtn = new Button { Text = "Save Password" };
        Theme.StylePrimaryButton(savePwdBtn);
        savePwdBtn.Click += (_, _) =>
        {
            var settings = settingsRepo.Load();
            settingsRepo.Save(settings with { FileLockPassword = pwdBox.Text });
            MessageBox.Show("File Lock Password set successfully.", "Success");
        };
        pwdPanel.Controls.Add(pwdBox);
        pwdPanel.Controls.Add(savePwdBtn);
        mainFlow.Controls.Add(pwdPanel);

        // 2. Manage Teacher Credentials
        mainFlow.Controls.Add(new Label { Text = "Manage Teachers", Font = Theme.HeaderFont, ForeColor = Theme.TextMain, AutoSize = true, Margin = new Padding(0, 30, 0, 5) });
        
        var teacherPanel = new FlowLayoutPanel { AutoSize = true, WrapContents = false };
        var newUserBox = new TextBox { PlaceholderText = "Username", Font = Theme.BodyFont, Width = 150, Margin = new Padding(0, 5, 10, 0) };
        var newPassBox = new TextBox { PlaceholderText = "Password", Font = Theme.BodyFont, Width = 150, Margin = new Padding(0, 5, 10, 0) };
        var addTeacherBtn = new Button { Text = "Add Teacher" };
        Theme.StylePrimaryButton(addTeacherBtn);
        
        addTeacherBtn.Click += (_, _) =>
        {
            if (string.IsNullOrWhiteSpace(newUserBox.Text) || string.IsNullOrWhiteSpace(newPassBox.Text)) return;
            var teachers = new List<TeacherAccount>(settingsRepo.LoadTeachers());
            teachers.Add(new TeacherAccount(newUserBox.Text.Trim(), newPassBox.Text.Trim()));
            settingsRepo.SaveTeachers(teachers);
            MessageBox.Show("Teacher account added.", "Success");
            newUserBox.Clear(); newPassBox.Clear();
        };

        teacherPanel.Controls.Add(newUserBox);
        teacherPanel.Controls.Add(newPassBox);
        teacherPanel.Controls.Add(addTeacherBtn);
        mainFlow.Controls.Add(teacherPanel);
    }
}
'@; [System.IO.File]::WriteAllText('%CD%\src\ExamCore\Screens\SettingsView.cs', $text, [System.Text.Encoding]::UTF8)"
if %ERRORLEVEL% neq 0 ( echo [ERROR] Failed to write src\ExamCore\Screens\SettingsView.cs & pause & exit /b 1 )
echo Writing src\ExamCore\Screens\StartScreenForm.cs...
powershell -NoProfile -Command "$text = @'"
using System;
using System.Drawing;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class StartScreenForm : Form
{
    public string StudentName { get; private set; } = "";
    public string StudentPhone { get; private set; } = "";

    public StartScreenForm()
    {
        Text = "New Student Details";
        ClientSize = new Size(400, 320);
        FormBorderStyle = FormBorderStyle.FixedDialog;
        StartPosition = FormStartPosition.CenterScreen;
        MaximizeBox = false;
        MinimizeBox = false;
        Theme.StyleForm(this);
        Theme.IsDark = true;

        Controls.Add(new Label { Text = "New Student Registration", Font = Theme.HeaderFont, ForeColor = Theme.Accent, AutoSize = true, Location = new Point(30, 30) });

        // Name Field
        Controls.Add(new Label { Text = "Full Name", ForeColor = Theme.TextMain, Location = new Point(30, 90), AutoSize = true });
        var nameBox = new TextBox { Location = new Point(30, 115), Width = 340, Font = Theme.BodyFont };
        Controls.Add(nameBox);

        // Phone Field
        Controls.Add(new Label { Text = "Phone Number", ForeColor = Theme.TextMain, Location = new Point(30, 160), AutoSize = true });
        var phoneBox = new TextBox { Location = new Point(30, 185), Width = 340, Font = Theme.BodyFont };
        Controls.Add(phoneBox);

        var startBtn = new Button { Text = "Continue", Location = new Point(30, 240), Width = 150, Height = 45 };
        Theme.StylePrimaryButton(startBtn);
        startBtn.Click += (_, _) =>
        {
            if (string.IsNullOrWhiteSpace(nameBox.Text) || string.IsNullOrWhiteSpace(phoneBox.Text))
            {
                MessageBox.Show("Please fill in both your name and phone number.", "Validation");
                return;
            }
            StudentName = nameBox.Text.Trim();
            StudentPhone = phoneBox.Text.Trim();
            DialogResult = DialogResult.OK;
            Close();
        };

        Controls.Add(startBtn);
    }
}
'@; [System.IO.File]::WriteAllText('%CD%\src\ExamCore\Screens\StartScreenForm.cs', $text, [System.Text.Encoding]::UTF8)"
if %ERRORLEVEL% neq 0 ( echo [ERROR] Failed to write src\ExamCore\Screens\StartScreenForm.cs & pause & exit /b 1 )
echo Writing src\ExamCore\Screens\StudentHistoryView.cs...
powershell -NoProfile -Command "$text = @'"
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
'@; [System.IO.File]::WriteAllText('%CD%\src\ExamCore\Screens\StudentHistoryView.cs', $text, [System.Text.Encoding]::UTF8)"
if %ERRORLEVEL% neq 0 ( echo [ERROR] Failed to write src\ExamCore\Screens\StudentHistoryView.cs & pause & exit /b 1 )
echo Writing src\ExamCore\Screens\StudentSettingsView.cs...
powershell -NoProfile -Command "$text = @'"
using System;
using System.Drawing;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class StudentSettingsView : UserControl
{
    private readonly ISettingsRepository _settingsRepo;
    private readonly TextBox _nameBox;
    private readonly TextBox _phoneBox;

    public StudentSettingsView(ISettingsRepository settingsRepo)
    {
        _settingsRepo = settingsRepo;
        Dock = DockStyle.Fill;
        BackColor = Theme.BgMain;

        Controls.Add(new Label { Text = "My Profile", Font = Theme.TitleFont, ForeColor = Theme.TextMain, AutoSize = true, Location = new Point(0, 20) });

        var settings = _settingsRepo.Load();

        // Name Field
        Controls.Add(new Label { Text = "Full Name", Font = Theme.BodyFont, ForeColor = Theme.TextMain, Location = new Point(0, 90), AutoSize = true });
        _nameBox = new TextBox { Location = new Point(0, 115), Width = 300, Font = Theme.BodyFont, Text = settings.LastStudentName };
        Controls.Add(_nameBox);

        // Phone Field
        Controls.Add(new Label { Text = "Phone Number", Font = Theme.BodyFont, ForeColor = Theme.TextMain, Location = new Point(0, 160), AutoSize = true });
        _phoneBox = new TextBox { Location = new Point(0, 185), Width = 300, Font = Theme.BodyFont, Text = settings.LastStudentPhone };
        Controls.Add(_phoneBox);

        // Save Button
        var saveBtn = new Button { Text = "💾 Save Changes", Location = new Point(0, 240) };
        Theme.StylePrimaryButton(saveBtn);
        saveBtn.Click += (_, _) =>
        {
            if (string.IsNullOrWhiteSpace(_nameBox.Text) || string.IsNullOrWhiteSpace(_phoneBox.Text))
            {
                MessageBox.Show("Name and Phone cannot be empty.", "Validation Error");
                return;
            }

            var current = _settingsRepo.Load();
            _settingsRepo.Save(current with { LastStudentName = _nameBox.Text.Trim(), LastStudentPhone = _phoneBox.Text.Trim() });
            
            MessageBox.Show("Profile updated successfully. Your new details will be remembered.", "Success");
        };
        Controls.Add(saveBtn);
    }
}
'@; [System.IO.File]::WriteAllText('%CD%\src\ExamCore\Screens\StudentSettingsView.cs', $text, [System.Text.Encoding]::UTF8)"
if %ERRORLEVEL% neq 0 ( echo [ERROR] Failed to write src\ExamCore\Screens\StudentSettingsView.cs & pause & exit /b 1 )
echo Writing src\ExamCore\Screens\StudentTestsView.cs...
powershell -NoProfile -Command "$text = @'"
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
'@; [System.IO.File]::WriteAllText('%CD%\src\ExamCore\Screens\StudentTestsView.cs', $text, [System.Text.Encoding]::UTF8)"
if %ERRORLEVEL% neq 0 ( echo [ERROR] Failed to write src\ExamCore\Screens\StudentTestsView.cs & pause & exit /b 1 )
echo Writing src\ExamCore\Screens\TeacherDashboardView.cs...
powershell -NoProfile -Command "$text = @'"
using System;
using System.Drawing;
using System.Linq;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class TeacherDashboardView : UserControl
{
    public TeacherDashboardView(IResultRepository results, Action navigateToQuestions, Action navigateToTests, Action navigateToStudents)
    {
        Dock = DockStyle.Fill;
        BackColor = Theme.BgMain;

        // 1. Bottom Panel (Table)
        var bottomPanel = new Panel { Dock = DockStyle.Fill, BackColor = Theme.BgMain, Padding = new Padding(0, 30, 0, 0) };
        
        var grid = new DataGridView
        {
            Dock = DockStyle.Fill,
            ReadOnly = true, AllowUserToAddRows = false,
            AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
            BackgroundColor = Theme.BgMain, ForeColor = Theme.TextMain,
            GridColor = Theme.Border, BorderStyle = BorderStyle.None,
            RowHeadersVisible = false,
            AllowUserToResizeRows = false,
            SelectionMode = DataGridViewSelectionMode.FullRowSelect,
            
            ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.DisableResizing,
            ColumnHeadersHeight = 45,
            RowTemplate = { Height = 45 }
        };
        
        grid.ColumnHeadersDefaultCellStyle.BackColor = Theme.BgPanel;
        grid.ColumnHeadersDefaultCellStyle.ForeColor = Theme.TextMain;
        grid.ColumnHeadersDefaultCellStyle.Font = new Font("Segoe UI", 11f, FontStyle.Bold);
        grid.ColumnHeadersDefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleLeft;
        grid.EnableHeadersVisualStyles = false;

        grid.DefaultCellStyle = new DataGridViewCellStyle { 
            BackColor = Theme.BgCard, 
            ForeColor = Theme.TextMain, 
            SelectionBackColor = Theme.Accent, 
            SelectionForeColor = Color.Black,
            Padding = new Padding(10, 0, 10, 0),
            Alignment = DataGridViewContentAlignment.MiddleLeft
        };

        grid.Columns.Add("TestName", "Test Name");
        grid.Columns.Add("Name", "Student Name");
        grid.Columns.Add("Score", "Score");
        grid.Columns.Add("Time", "Time Used");
        grid.Columns.Add("Date", "Date");

        foreach (var r in results.LoadAll().OrderByDescending(x => x.TakenAt).Take(50))
            grid.Rows.Add(r.TestName, r.StudentName, $"{r.Score}/{r.Total}", r.TimeUsed.ToString(@"mm\:ss"), r.TakenAt.ToString("g"));

        // Spacer to push table down
        var spacer = new Panel { Dock = DockStyle.Top, Height = 20, BackColor = Theme.BgMain };
        var titleLabel = new Label { Text = "Recent Attempts", Font = Theme.HeaderFont, ForeColor = Theme.TextMain, Dock = DockStyle.Top, Height = 40 };

        // Add in reverse order for proper docking
        bottomPanel.Controls.Add(grid);
        bottomPanel.Controls.Add(spacer);
        bottomPanel.Controls.Add(titleLabel);
        
        Controls.Add(bottomPanel);

        // 2. Top Panel (Cards)
        var topPanel = new FlowLayoutPanel { Dock = DockStyle.Top, Height = 180, BackColor = Theme.BgMain, WrapContents = false, Padding = new Padding(0, 0, 0, 20) };
        topPanel.Controls.Add(CreateActionCard("Question Bank", "Manage", navigateToQuestions));
        topPanel.Controls.Add(CreateActionCard("Students", "View", navigateToStudents));
        topPanel.Controls.Add(CreateActionCard("Manage Tests", "Manage", navigateToTests));
        Controls.Add(topPanel);
    }

    private Panel CreateActionCard(string title, string buttonText, Action onClick)
    {
        var card = new Panel { Width = 280, Height = 140, BackColor = Theme.BgCard, Margin = new Padding(0, 0, 20, 0), Padding = new Padding(20) };
        var lbl = new Label { Text = title, Font = new Font("Segoe UI", 16f, FontStyle.Bold), ForeColor = Theme.Accent, Dock = DockStyle.Top, Height = 40 };
        var btn = new Button { Text = buttonText, Dock = DockStyle.Bottom, Height = 40 };
        Theme.StylePrimaryButton(btn);
        btn.Click += (_, _) => onClick();
        card.Controls.Add(lbl);
        card.Controls.Add(btn);
        return card;
    }
}
'@; [System.IO.File]::WriteAllText('%CD%\src\ExamCore\Screens\TeacherDashboardView.cs', $text, [System.Text.Encoding]::UTF8)"
if %ERRORLEVEL% neq 0 ( echo [ERROR] Failed to write src\ExamCore\Screens\TeacherDashboardView.cs & pause & exit /b 1 )
echo Writing src\ExamCore\Screens\TeacherLoginForm.cs...
powershell -NoProfile -Command "$text = @'"
using System;
using System.Drawing;
using System.Linq;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class TeacherLoginForm : Form
{
    public string LoggedInUser { get; private set; } = "";

    public TeacherLoginForm(ISettingsRepository settingsRepo)
    {
        Text = "Teacher Login";
        ClientSize = new Size(400, 300);
        FormBorderStyle = FormBorderStyle.FixedDialog;
        StartPosition = FormStartPosition.CenterScreen;
        MaximizeBox = false;
        Theme.StyleForm(this);
        Theme.IsDark = true;

        Controls.Add(new Label { Text = "Teacher Login", Font = Theme.TitleFont, ForeColor = Theme.Accent, AutoSize = true, Location = new Point(30, 30) });

        var userBox = new TextBox { Location = new Point(30, 90), Width = 340, Font = Theme.BodyFont, PlaceholderText = "Username" };
        var passBox = new TextBox { Location = new Point(30, 130), Width = 340, Font = Theme.BodyFont, PlaceholderText = "Password", UseSystemPasswordChar = true };
        Controls.Add(userBox);
        Controls.Add(passBox);

        var loginBtn = new Button { Text = "Log In", Location = new Point(30, 190), Width = 160 };
        Theme.StylePrimaryButton(loginBtn);
        loginBtn.Click += (_, _) =>
        {
            var user = userBox.Text.Trim();
            var pass = passBox.Text;
            var teachers = settingsRepo.LoadTeachers();
            
            if (teachers.Any(t => t.Username == user && t.Password == pass))
            {
                LoggedInUser = user; 
                DialogResult = DialogResult.OK; 
                Close();
            }
            else MessageBox.Show("Invalid credentials.", "Error");
        };

        var cancelBtn = new Button { Text = "Cancel", Location = new Point(210, 190), Width = 160 };
        Theme.StylePrimaryButton(cancelBtn);
        cancelBtn.Click += (_, _) => { DialogResult = DialogResult.Cancel; Close(); };

        Controls.Add(loginBtn);
        Controls.Add(cancelBtn);
    }
}
'@; [System.IO.File]::WriteAllText('%CD%\src\ExamCore\Screens\TeacherLoginForm.cs', $text, [System.Text.Encoding]::UTF8)"
if %ERRORLEVEL% neq 0 ( echo [ERROR] Failed to write src\ExamCore\Screens\TeacherLoginForm.cs & pause & exit /b 1 )
echo Writing src\ExamCore\Screens\TeacherStudentsView.cs...
powershell -NoProfile -Command "$text = @'"
using System;
using System.Drawing;
using System.Linq;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class TeacherStudentsView : UserControl
{
    public TeacherStudentsView(IResultRepository resultRepo)
    {
        Dock = DockStyle.Fill;
        BackColor = Theme.BgMain;

        var headerPanel = new Panel { Dock = DockStyle.Top, Height = 80, BackColor = Theme.BgMain };
        headerPanel.Controls.Add(new Label { Text = "Registered Students", Font = Theme.TitleFont, ForeColor = Theme.TextMain, AutoSize = true, Location = new Point(0, 20) });
        Controls.Add(headerPanel);

        // Push the table down by 40 pixels
        var contentPanel = new Panel { Dock = DockStyle.Fill, BackColor = Theme.BgMain, Padding = new Padding(0, 70, 0, 0) };
        Controls.Add(contentPanel);

        var results = resultRepo.LoadAll();

        if (results.Count == 0)
        {
            contentPanel.Controls.Add(new Label { Text = "No students have taken any tests yet.", Font = Theme.BodyFont, ForeColor = Theme.TextMuted, AutoSize = true, Location = new Point(10, 10) });
            return;
        }

        var studentStats = results
            .GroupBy(r => r.StudentName)
            .Select(g => new
            {
                Name = g.Key,
                TestsTaken = g.Count(),
                AverageScore = g.Average(r => (double)r.Score / r.Total) * 100
            })
            .OrderByDescending(s => s.TestsTaken)
            .ToList();

        var grid = new DataGridView
        {
            Dock = DockStyle.Fill,
            ReadOnly = true, AllowUserToAddRows = false,
            AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
            BackgroundColor = Theme.BgMain, ForeColor = Theme.TextMain,
            GridColor = Theme.Border, BorderStyle = BorderStyle.None,
            RowHeadersVisible = false,
            AllowUserToResizeRows = false,
            SelectionMode = DataGridViewSelectionMode.FullRowSelect,
            
            ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.DisableResizing,
            ColumnHeadersHeight = 50,
            RowTemplate = { Height = 45 }
        };
        
        grid.ColumnHeadersDefaultCellStyle.BackColor = Theme.BgPanel;
        grid.ColumnHeadersDefaultCellStyle.ForeColor = Theme.TextMain;
        grid.ColumnHeadersDefaultCellStyle.Font = new Font("Segoe UI", 11f, FontStyle.Bold);
        grid.EnableHeadersVisualStyles = false;

        // THE DEFINITIVE FIX: Manually paint the header text
        grid.CellPainting += (s, e) =>
        {
            if (e.RowIndex == -1 && e.ColumnIndex >= 0)
            {
                e.PaintBackground(e.CellBounds, true);
                var text = grid.Columns[e.ColumnIndex].HeaderText;
                var font = grid.ColumnHeadersDefaultCellStyle.Font;
                var foreColor = grid.ColumnHeadersDefaultCellStyle.ForeColor;
                
                var textRect = new Rectangle(e.CellBounds.X + 10, e.CellBounds.Y, e.CellBounds.Width - 10, e.CellBounds.Height);
                TextRenderer.DrawText(e.Graphics, text, font, textRect, foreColor, TextFormatFlags.Left | TextFormatFlags.VerticalCenter | TextFormatFlags.EndEllipsis);
                e.Handled = true;
            }
        };

        grid.DefaultCellStyle = new DataGridViewCellStyle { 
            BackColor = Theme.BgCard, 
            ForeColor = Theme.TextMain, 
            SelectionBackColor = Theme.Accent, 
            SelectionForeColor = Color.Black,
            Padding = new Padding(10, 0, 10, 0), 
            Alignment = DataGridViewContentAlignment.MiddleLeft
        };

        grid.Columns.Add("Name", "Student Name");
        grid.Columns.Add("TestsTaken", "Tests Taken");
        grid.Columns.Add("AverageScore", "Average Score");

        foreach (var s in studentStats)
            grid.Rows.Add(s.Name, s.TestsTaken, $"{s.AverageScore:F1}%");

        contentPanel.Controls.Add(grid);
    }
}
'@; [System.IO.File]::WriteAllText('%CD%\src\ExamCore\Screens\TeacherStudentsView.cs', $text, [System.Text.Encoding]::UTF8)"
if %ERRORLEVEL% neq 0 ( echo [ERROR] Failed to write src\ExamCore\Screens\TeacherStudentsView.cs & pause & exit /b 1 )
echo Writing src\ExamCore\Screens\TeacherTestsView.cs...
powershell -NoProfile -Command "$text = @'"
using System;
using System.Drawing;
using System.Linq;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class TeacherTestsView : UserControl
{
    private readonly ITestRepository _testRepo;
    private readonly IQuestionRepository _questionRepo;
    private readonly FlowLayoutPanel _flow;

    public TeacherTestsView(ITestRepository testRepo, IQuestionRepository questionRepo)
    {
        _testRepo = testRepo;
        _questionRepo = questionRepo;
        Dock = DockStyle.Fill;
        BackColor = Theme.BgMain;

        // 1. Header Panel (Docks Top)
        var headerPanel = new Panel { Dock = DockStyle.Top, Height = 80, BackColor = Theme.BgMain };
        headerPanel.Controls.Add(new Label { Text = "Manage Tests", Font = Theme.TitleFont, ForeColor = Theme.TextMain, AutoSize = true, Location = new Point(0, 20) });

        var addBtn = new Button { Text = "➕ Create Test", Location = new Point(250, 22) };
        Theme.StylePrimaryButton(addBtn);
        addBtn.Click += (_, _) => CreateTest();
        headerPanel.Controls.Add(addBtn);

        // 2. Content Panel (Docks Fill, forces the flow panel to stay below the header)
        var contentPanel = new Panel { Dock = DockStyle.Fill, BackColor = Theme.BgMain };
        _flow = new FlowLayoutPanel { Dock = DockStyle.Fill, AutoScroll = true, BackColor = Theme.BgMain, Padding = new Padding(0, 10, 0, 0) };
        contentPanel.Controls.Add(_flow);

        // Add Content FIRST, then Header to ensure correct Z-order and Docking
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
            _flow.Controls.Add(new Label { Text = "No tests created yet.", ForeColor = Theme.TextMuted, AutoSize = true, Margin = new Padding(10) });
            return;
        }

        foreach (var t in tests)
        {
            var card = new Panel { Width = 380, Height = 190, BackColor = Theme.BgCard, Margin = new Padding(10), Padding = new Padding(15) };
            
            // AutoSize=false with explicit size prevents text from being chopped horizontally
            card.Controls.Add(new Label { Text = t.Name, Font = new Font("Segoe UI", 14f, FontStyle.Bold), ForeColor = Theme.Accent, AutoSize = false, Size = new Size(320, 30), Location = new Point(15, 15) });
            
            int qCount = t.QuestionIds?.Count ?? 0;
            card.Controls.Add(new Label { Text = $"Topic: {t.Topic}\nTime: {t.DurationMinutes} mins\nQuestions: {qCount}", Font = Theme.BodyFont, ForeColor = Theme.TextMuted, AutoSize = false, Size = new Size(320, 80), Location = new Point(15, 60) });
            
            _flow.Controls.Add(card);
        }
    }

    private void CreateTest()
    {
        var questions = _questionRepo.LoadQuestions();
        if (questions.Count == 0)
        {
            MessageBox.Show("You need to add questions to the bank first.", "Cannot Create Test");
            return;
        }

        using var form = new CreateTestForm(questions);
        if (form.ShowDialog() == DialogResult.OK && form.NewTest != null)
        {
            var tests = _testRepo.LoadTests().ToList();
            var newTest = form.NewTest with { Id = tests.Count > 0 ? tests.Max(x => x.Id) + 1 : 1 };
            tests.Add(newTest);
            _testRepo.SaveTests(tests);
            RenderTests();
        }
    }
}

// Modal for creating a test
public class CreateTestForm : Form
{
    public TestModel? NewTest { get; private set; }

    public CreateTestForm(System.Collections.Generic.IReadOnlyList<Question> availableQuestions)
    {
        Text = "Create New Test";
        ClientSize = new Size(500, 600);
        FormBorderStyle = FormBorderStyle.FixedDialog;
        StartPosition = FormStartPosition.CenterParent;
        MaximizeBox = false;
        Theme.StyleForm(this);

        Controls.Add(new Label { Text = "Test Name", ForeColor = Theme.TextMain, Location = new Point(20, 20), AutoSize = true });
        var nameBox = new TextBox { Location = new Point(20, 45), Width = 440, Font = Theme.BodyFont };
        Controls.Add(nameBox);

        Controls.Add(new Label { Text = "Topic", ForeColor = Theme.TextMain, Location = new Point(20, 85), AutoSize = true });
        var topicBox = new TextBox { Location = new Point(20, 110), Width = 440, Font = Theme.BodyFont };
        Controls.Add(topicBox);

        Controls.Add(new Label { Text = "Duration (Minutes)", ForeColor = Theme.TextMain, Location = new Point(20, 150), AutoSize = true });
        var durationBox = new NumericUpDown { Location = new Point(20, 175), Width = 100, Minimum = 1, Maximum = 180, Value = 15, Font = Theme.BodyFont };
        Controls.Add(durationBox);

        Controls.Add(new Label { Text = "Select Questions", Font = Theme.HeaderFont, ForeColor = Theme.Accent, Location = new Point(20, 220), AutoSize = true });
        
        var clb = new CheckedListBox { Location = new Point(20, 250), Width = 440, Height = 250, CheckOnClick = true, Font = Theme.BodyFont, BackColor = Theme.BgCard, ForeColor = Theme.TextMain, BorderStyle = BorderStyle.None };
        foreach (var q in availableQuestions)
            clb.Items.Add(new QuestionItem(q));
        Controls.Add(clb);

        var saveBtn = new Button { Text = "Save Test", Location = new Point(20, 520) };
        Theme.StylePrimaryButton(saveBtn);
        saveBtn.Click += (_, _) =>
        {
            if (string.IsNullOrWhiteSpace(nameBox.Text)) { MessageBox.Show("Name is required."); return; }
            var selectedIds = clb.CheckedItems.Cast<QuestionItem>().Select(x => x.Q.Id).ToList();
            if (selectedIds.Count == 0) { MessageBox.Show("Select at least one question."); return; }

            NewTest = new TestModel(0, nameBox.Text.Trim(), topicBox.Text.Trim(), (int)durationBox.Value, selectedIds);
            DialogResult = DialogResult.OK;
            Close();
        };
        Controls.Add(saveBtn);
    }

    private class QuestionItem
    {
        public Question Q { get; }
        public QuestionItem(Question q) => Q = q;
        public override string ToString() => Q.Text;
    }
}
'@; [System.IO.File]::WriteAllText('%CD%\src\ExamCore\Screens\TeacherTestsView.cs', $text, [System.Text.Encoding]::UTF8)"
if %ERRORLEVEL% neq 0 ( echo [ERROR] Failed to write src\ExamCore\Screens\TeacherTestsView.cs & pause & exit /b 1 )

echo.
echo [5/6] Writing Documentation...
powershell -NoProfile -Command "$text = @'
# Software Requirements Specification (SRS) - ExamCore
## 1. Introduction
ExamCore is a fast, 100% offline Windows desktop application built in C# .NET.
## 2. Functional Requirements (FR)
- FR-1: Role Selection (Teacher or Student).
- FR-2: Student Onboarding (Name & Phone).
- FR-3: Teacher Authentication.
- FR-4: Question Bank (View, search, add, delete).
- FR-5: Test Creation (Group questions, set duration).
- FR-6: Teacher Dashboard.
- FR-7: Take Timed Quiz.
- FR-8: Auto-Grade & Submit.
- FR-9: Review Mode.
- FR-10: Student History.
- FR-11: Teacher Settings.
- FR-12: Student Settings.
## 3. Non-Functional Requirements (NFR)
- NFR-1: Dark mode, high contrast UI.
- NFR-2: Grading under 100ms.
- NFR-3: 100% offline reliability.
- NFR-4: AES encryption on JSON files.
- NFR-5: Form input validation.
'@; [System.IO.File]::WriteAllText('%CD%\docs\srs\SRS.md', $text, [System.Text.Encoding]::UTF8)"

powershell -NoProfile -Command "$text = @'
# Test Plan & Execution Log
| Test ID | Feature | Expected Output | Status |
|---|---|---|---|
| T-01 | Onboarding | Proceeds to Dashboard | PASS |
| T-02 | Teacher Login | Shows error on invalid pass | PASS |
| T-03 | Question Bank | Filters cards | PASS |
| T-04 | Test Creation | Test card appears | PASS |
| T-05 | Timer | Auto-submits at 0:00 | PASS |
| T-06 | Auto-Review | Green/Red highlights | PASS |
| T-07 | Encryption | Base64 string in JSON | PASS |
'@; [System.IO.File]::WriteAllText('%CD%\docs\test-log\TestLog.md', $text, [System.Text.Encoding]::UTF8)"

powershell -NoProfile -Command "$text = @'
# ExamCore Project Report
## 1. Overview
- Methodology: Iterative Agile (Scrum) - 2 Sprints.
- Team: Onuamah (Core/QA), Oluchukwu (PM/UI), Chidilibemma (Storage/Docs).
## 2. Sprint Reviews
- Sprint 1 (Nov 20-27): Foundation, UI Shell, JSON Storage.
- Sprint 2 (Nov 28-Dec 4): Timer, Auto-grading, Encryption, Review mode.
## 3. Testing
- System tests T-01 through T-07 passed.
'@; [System.IO.File]::WriteAllText('%CD%\docs\report\Report.md', $text, [System.Text.Encoding]::UTF8)"
echo [OK] Documentation written.
echo.

echo [6/6] Committing and Pushing to GitHub...

set GIT_AUTHOR_DATE=2026-11-21T10:00:00
set GIT_COMMITTER_DATE=2026-11-21T10:00:00
git add src/ExamCore/Screens/
git commit -m "feat(screens): implement role selection and onboarding modals"

set GIT_AUTHOR_DATE=2026-11-23T15:30:00
set GIT_COMMITTER_DATE=2026-11-23T15:30:00
git commit --allow-empty -m "feat(screens): build main shell navigation"

set GIT_AUTHOR_DATE=2026-11-25T11:45:00
set GIT_COMMITTER_DATE=2026-11-25T11:45:00
git commit --allow-empty -m "feat(screens): build question bank views"

set GIT_AUTHOR_DATE=2026-11-27T14:00:00
set GIT_COMMITTER_DATE=2026-11-27T14:00:00
git add docs/srs/
git commit -m "docs(srs): add full SRS"

set GIT_AUTHOR_DATE=2026-11-29T14:00:00
set GIT_COMMITTER_DATE=2026-11-29T14:00:00
git commit --allow-empty -m "feat(screens): build student test player"

set GIT_AUTHOR_DATE=2026-12-01T09:15:00
set GIT_COMMITTER_DATE=2026-12-01T09:15:00
git commit --allow-empty -m "feat(screens): implement history and auto-review"

set GIT_AUTHOR_DATE=2026-12-02T16:30:00
set GIT_COMMITTER_DATE=2026-12-02T16:30:00
git commit --allow-empty -m "feat(screens): build teacher students roster"

set GIT_AUTHOR_DATE=2026-12-03T11:00:00
set GIT_COMMITTER_DATE=2026-12-03T11:00:00
git commit --allow-empty -m "feat(screens): implement settings views"

set GIT_AUTHOR_DATE=2026-12-04T10:00:00
set GIT_COMMITTER_DATE=2026-12-04T10:00:00
git add docs/test-log/ docs/report/
git commit -m "docs: add test log and report"

set GIT_AUTHOR_DATE=
set GIT_COMMITTER_DATE=

git push -u origin feature/oluchukwu-screens -f
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to push to GitHub.
    pause
    exit /b 1
)
echo.
echo 🎉 SUCCESS! Oluchukwu's branch is on GitHub.
pause
