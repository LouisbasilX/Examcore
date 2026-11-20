#!/usr/bin/env bash
set -euo pipefail

write() {
  local f="$1"
  [ -f "$f" ] && { echo "    backing up $f → $f.bak"; cp "$f" "$f.bak"; }
  mkdir -p "$(dirname "$f")"
  cat > "$f"
  echo "    wrote $f"
}

echo "==> Overwriting Contracts (Models + Interfaces)"
write src/ExamCore/Contracts/Contracts.cs << 'EOF'
using System;
using System.Collections.Generic;

namespace ExamCore.Contracts;

public record Question(int Id, string Topic, string Text, IReadOnlyList<string> Options, int CorrectIndex);
public record TestModel(int Id, string Name, string Topic, int DurationMinutes, List<int> QuestionIds);
public record ExamResult(string StudentName, DateTime TakenAt, int Score, int Total, TimeSpan TimeUsed, bool AutoSubmitted);
public record TeacherAccount(string Username, string Password);
public record AppSettings(bool IsDarkMode, string FileLockPassword);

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
EOF

echo "==> Overwriting Theme.cs for modern card-based UI"
write src/ExamCore/Contracts/Theme.cs << 'EOF'
using System.Drawing;
using System.Windows.Forms;

namespace ExamCore.Contracts;

public static class Theme
{
    public static bool IsDark { get; set; } = true;

    public static Color BgMain => IsDark ? Color.FromArgb(18, 18, 18) : Color.FromArgb(245, 245, 245);
    public static Color BgPanel => IsDark ? Color.FromArgb(28, 28, 28) : Color.White;
    public static Color BgCard => IsDark ? Color.FromArgb(38, 38, 38) : Color.FromArgb(255, 255, 255);
    public static Color TextMain => IsDark ? Color.White : Color.Black;
    public static Color TextMuted => IsDark ? Color.Gray : Color.DimGray;
    public static Color Accent => Color.FromArgb(212, 175, 55); // Gold
    public static Color Border => IsDark ? Color.FromArgb(50, 50, 50) : Color.LightGray;

    public static readonly Font TitleFont = new("Segoe UI", 20f, FontStyle.Bold);
    public static readonly Font HeaderFont = new("Segoe UI", 14f, FontStyle.Bold);
    public static readonly Font BodyFont = new("Segoe UI", 11f, FontStyle.Regular);
    public static readonly Font NavFont = new("Segoe UI", 12f, FontStyle.Bold);

    public static void StyleForm(Form form)
    {
        form.BackColor = BgMain;
        form.ForeColor = TextMain;
        form.Font = BodyFont;
    }

    public static void StylePrimaryButton(Button btn)
    {
        btn.BackColor = Accent;
        btn.ForeColor = Color.Black;
        btn.FlatStyle = FlatStyle.Flat;
        btn.FlatAppearance.BorderSize = 0;
        btn.Font = new Font("Segoe UI", 10f, FontStyle.Bold);
        btn.Cursor = Cursors.Hand;
        btn.Height = 36;
    }

    public static void StyleNavButton(Button btn)
    {
        btn.BackColor = BgPanel;
        btn.ForeColor = TextMain;
        btn.FlatStyle = FlatStyle.Flat;
        btn.FlatAppearance.BorderSize = 0;
        btn.FlatAppearance.MouseOverBackColor = IsDark ? Color.FromArgb(45, 45, 45) : Color.FromArgb(230, 230, 230);
        btn.Font = NavFont;
        btn.TextAlign = ContentAlignment.MiddleLeft;
        btn.Padding = new Padding(20, 0, 0, 0);
        btn.Height = 50;
        btn.Cursor = Cursors.Hand;
    }
}
EOF

echo "==> Updating Storage layer (Encryption & Repositories)"
write src/ExamCore/Storage/Crypto.cs << 'EOF'
using System;
using System.IO;
using System.Security.Cryptography;
using System.Text;

namespace ExamCore.Storage;

public static class Crypto
{
    public static string Encrypt(string plainText, string password)
    {
        if (string.IsNullOrEmpty(password)) return plainText;
        using var aes = Aes.Create();
        aes.Key = SHA256.HashData(Encoding.UTF8.GetBytes(password));
        aes.IV = new byte[16];
        using var encryptor = aes.CreateEncryptor(aes.Key, aes.IV);
        using var ms = new MemoryStream();
        using (var cs = new CryptoStream(ms, encryptor, CryptoStreamMode.Write))
        using (var sw = new StreamWriter(cs)) sw.Write(plainText);
        return Convert.ToBase64String(ms.ToArray());
    }

    public static string Decrypt(string cipherText, string password)
    {
        if (string.IsNullOrEmpty(password)) return cipherText;
        try
        {
            using var aes = Aes.Create();
            aes.Key = SHA256.HashData(Encoding.UTF8.GetBytes(password));
            aes.IV = new byte[16];
            using var decryptor = aes.CreateDecryptor(aes.Key, aes.IV);
            using var ms = new MemoryStream(Convert.FromBase64String(cipherText));
            using var cs = new CryptoStream(ms, decryptor, CryptoStreamMode.Read);
            using var sr = new StreamReader(cs);
            return sr.ReadToEnd();
        }
        catch { return string.Empty; }
    }
}
EOF

write src/ExamCore/Storage/JsonRepositories.cs << 'EOF'
using System;
using System.Collections.Generic;
using System.IO;
using System.Text.Json;
using ExamCore.Contracts;

namespace ExamCore.Storage;

public class SettingsRepository : ISettingsRepository
{
    private readonly string _dir = Path.Combine(AppContext.BaseDirectory, "Data");
    private readonly string _path;
    private readonly string _tPath;

    public SettingsRepository()
    {
        Directory.CreateDirectory(_dir);
        _path = Path.Combine(_dir, "settings.json");
        _tPath = Path.Combine(_dir, "teachers.json");
    }

    public AppSettings Load()
    {
        if (!File.Exists(_path)) return new AppSettings(false, "");
        try { return JsonSerializer.Deserialize<AppSettings>(File.ReadAllText(_path)) ?? new AppSettings(false, ""); }
        catch { return new AppSettings(false, ""); }
    }

    public void Save(AppSettings settings) => File.WriteAllText(_path, JsonSerializer.Serialize(settings));

    public IReadOnlyList<TeacherAccount> LoadTeachers()
    {
        if (!File.Exists(_tPath)) return new List<TeacherAccount> { new("teacher", "examcore") };
        try { return JsonSerializer.Deserialize<List<TeacherAccount>>(File.ReadAllText(_tPath)) ?? new(); }
        catch { return new(); }
    }

    public void SaveTeachers(IReadOnlyList<TeacherAccount> teachers) => File.WriteAllText(_tPath, JsonSerializer.Serialize(teachers));
}

public class JsonQuestionRepository : IQuestionRepository
{
    private readonly string _path = Path.Combine(AppContext.BaseDirectory, "Data", "questions.json");
    private readonly ISettingsRepository _settings;
    public JsonQuestionRepository(ISettingsRepository settings) => _settings = settings;

    public IReadOnlyList<Question> LoadQuestions()
    {
        if (!File.Exists(_path)) return new List<Question>();
        var pwd = _settings.Load().FileLockPassword;
        var raw = File.ReadAllText(_path);
        var json = Crypto.Decrypt(raw, pwd);
        try { return JsonSerializer.Deserialize<List<Question>>(json) ?? new(); } catch { return new(); }
    }

    public void SaveQuestions(IReadOnlyList<Question> questions)
    {
        var pwd = _settings.Load().FileLockPassword;
        var json = JsonSerializer.Serialize(questions, new JsonSerializerOptions { WriteIndented = true });
        File.WriteAllText(_path, Crypto.Encrypt(json, pwd));
    }
}

public class JsonTestRepository : ITestRepository
{
    private readonly string _path = Path.Combine(AppContext.BaseDirectory, "Data", "tests.json");
    private readonly ISettingsRepository _settings;
    public JsonTestRepository(ISettingsRepository settings) => _settings = settings;

    public IReadOnlyList<TestModel> LoadTests()
    {
        if (!File.Exists(_path)) return new List<TestModel>();
        var pwd = _settings.Load().FileLockPassword;
        var json = Crypto.Decrypt(File.ReadAllText(_path), pwd);
        try { return JsonSerializer.Deserialize<List<TestModel>>(json) ?? new(); } catch { return new(); }
    }

    public void SaveTests(IReadOnlyList<TestModel> tests)
    {
        var pwd = _settings.Load().FileLockPassword;
        var json = JsonSerializer.Serialize(tests, new JsonSerializerOptions { WriteIndented = true });
        File.WriteAllText(_path, Crypto.Encrypt(json, pwd));
    }
}

public class JsonResultRepository : IResultRepository
{
    private readonly string _path = Path.Combine(AppContext.BaseDirectory, "Data", "results.json");
    public void Save(ExamResult result)
    {
        var all = LoadAll().ToList();
        all.Add(result);
        File.WriteAllText(_path, JsonSerializer.Serialize(all, new JsonSerializerOptions { WriteIndented = true }));
    }
    public IReadOnlyList<ExamResult> LoadAll()
    {
        if (!File.Exists(_path)) return new List<ExamResult>();
        try { return JsonSerializer.Deserialize<List<ExamResult>>(File.ReadAllText(_path)) ?? new(); } catch { return new(); }
    }
}
EOF

echo "==> Core Engine"
write src/ExamCore/Core/ExamClock.cs << 'EOF'
using System;
namespace ExamCore.Core;
public sealed class ExamClock
{
    private readonly DateTimeOffset _start;
    private readonly TimeSpan _limit;
    public ExamClock(TimeSpan limit) { _limit = limit; _start = DateTimeOffset.UtcNow; }
    public TimeSpan Remaining => IsExpired ? TimeSpan.Zero : _limit - (DateTimeOffset.UtcNow - _start);
    public TimeSpan Elapsed => DateTimeOffset.UtcNow - _start;
    public bool IsExpired => Elapsed >= _limit;
}
EOF

write src/ExamCore/Core/GradingService.cs << 'EOF'
using System;
using System.Collections.Generic;
using System.Linq;
using ExamCore.Contracts;
namespace ExamCore.Core;
public sealed class GradingService
{
    public ExamResult Grade(string studentName, IReadOnlyList<Question> questions, IReadOnlyDictionary<int, int> answers, TimeSpan timeUsed, bool autoSubmitted)
    {
        int score = questions.Count(q => answers.TryGetValue(q.Id, out var a) && a == q.CorrectIndex);
        return new ExamResult(studentName, DateTime.Now, score, questions.Count, timeUsed, autoSubmitted);
    }
}
EOF

echo "==> UI Shell & Views"
write src/ExamCore/Screens/MainShellForm.cs << 'EOF'
using System;
using System.Drawing;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class MainShellForm : Form
{
    public Panel SidePanel { get; private set; }
    public Panel ContentPanel { get; private set; }
    public Panel HeaderPanel { get; private set; }

    public MainShellForm(string title)
    {
        Text = title;
        WindowState = FormWindowState.Maximized;
        FormBorderStyle = FormBorderStyle.None;
        FormRevealMode = FormRevealMode.Deferred;
        Theme.StyleForm(this);

        // Side Panel
        SidePanel = new Panel { Dock = DockStyle.Left, Width = 240, BackColor = Theme.BgPanel, Padding = new Padding(0, 20, 0, 0) };
        var border = new Panel { Dock = DockStyle.Right, Width = 1, BackColor = Theme.Border };
        SidePanel.Controls.Add(border);
        Controls.Add(SidePanel);

        // Header (Top Bar)
        HeaderPanel = new Panel { Dock = DockStyle.Top, Height = 60, BackColor = Theme.BgMain, Padding = new Padding(20, 0, 20, 0) };
        Controls.Add(HeaderPanel);

        // Main Content
        ContentPanel = new Panel { Dock = DockStyle.Fill, BackColor = Theme.BgMain, Padding = new Padding(30) };
        Controls.Add(ContentPanel);
    }

    public void AddNavButton(string text, Action onClick)
    {
        var btn = new Button { Text = text, Dock = DockStyle.Top };
        Theme.StyleNavButton(btn);
        btn.Click += (_, _) => onClick();
        SidePanel.Controls.Add(btn);
        btn.BringToFront();
    }
}
EOF

write src/ExamCore/Screens/TeacherDashboardView.cs << 'EOF'
using System;
using System.Drawing;
using System.Linq;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class TeacherDashboardView : UserControl
{
    public TeacherDashboardView(IResultRepository results)
    {
        Dock = DockStyle.Fill;
        BackColor = Theme.BgMain;

        Controls.Add(new Label { Text = "Recent Attempts", Font = Theme.TitleFont, ForeColor = Theme.TextMain, AutoSize = true, Location = new Point(0, 0) });

        var grid = new DataGridView
        {
            Location = new Point(0, 50),
            Size = new Size(800, 400),
            Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right | AnchorStyles.Bottom,
            ReadOnly = true, AllowUserToAddRows = false,
            AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
            BackgroundColor = Theme.BgMain, ForeColor = Theme.TextMain,
            GridColor = Theme.Border, BorderStyle = BorderStyle.None,
            DefaultCellStyle = new DataGridViewCellStyle { BackColor = Theme.BgCard, ForeColor = Theme.TextMain, SelectionBackColor = Theme.Accent, SelectionForeColor = Color.Black }
        };
        grid.ColumnHeadersDefaultCellStyle.BackColor = Theme.BgPanel;
        grid.ColumnHeadersDefaultCellStyle.ForeColor = Theme.TextMain;
        grid.ColumnHeadersDefaultCellStyle.Font = new Font("Segoe UI", 10f, FontStyle.Bold);
        grid.EnableHeadersVisualStyles = false;

        grid.Columns.Add("Name", "Student");
        grid.Columns.Add("Score", "Score");
        grid.Columns.Add("Time", "Time Used");
        grid.Columns.Add("Date", "Date");

        foreach (var r in results.LoadAll().OrderByDescending(x => x.TakenAt).Take(50))
            grid.Rows.Add(r.StudentName, $"{r.Score}/{r.Total}", r.TimeUsed.ToString(@"mm\:ss"), r.TakenAt.ToString("g"));

        Controls.Add(grid);
    }
}
EOF

write src/ExamCore/Screens/QuestionBankView.cs << 'EOF'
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

        var topPanel = new Panel { Dock = DockStyle.Top, Height = 60, BackColor = Theme.BgMain };
        topPanel.Controls.Add(new Label { Text = "Question Bank", Font = Theme.TitleFont, ForeColor = Theme.TextMain, AutoSize = true, Location = new Point(0, 10) });

        var searchBox = new TextBox { Location = new Point(250, 15), Width = 200, Font = Theme.BodyFont, PlaceholderText = "Search questions..." };
        searchBox.TextChanged += (_, _) => Filter(searchBox.Text);
        topPanel.Controls.Add(searchBox);

        var addBtn = new Button { Text = "+ Add Question", Location = new Point(470, 12), Width = 150 };
        Theme.StylePrimaryButton(addBtn);
        addBtn.Click += (_, _) => AddQuestion();
        topPanel.Controls.Add(addBtn);

        Controls.Add(topPanel);

        _flow = new FlowLayoutPanel { Dock = DockStyle.Fill, AutoScroll = true, BackColor = Theme.BgMain, Padding = new Padding(0, 10, 0, 0) };
        Controls.Add(_flow);

        _allQuestions = _repo.LoadQuestions().ToList();
        RenderCards(_allQuestions);
    }

    private void Filter(string term)
    {
        var filtered = string.IsNullOrWhiteSpace(term) ? _allQuestions : _allQuestions.Where(q => q.Text.Contains(term, StringComparison.OrdinalIgnoreCase) || q.Topic.Contains(term, StringComparison.OrdinalIgnoreCase)).ToList();
        RenderCards(filtered);
    }

    private void RenderCards(List<Question> questions)
    {
        _flow.Controls.Clear();
        foreach (var q in questions)
        {
            var card = new Panel { Width = 350, Height = 160, BackColor = Theme.BgCard, Margin = new Padding(10), Padding = new Padding(15) };
            
            card.Controls.Add(new Label { Text = q.Topic.ToUpper(), Font = new Font("Segoe UI", 8f, FontStyle.Bold), ForeColor = Theme.Accent, AutoSize = true, Location = new Point(15, 15) });
            card.Controls.Add(new Label { Text = q.Text, Font = new Font("Segoe UI", 11f, FontStyle.Bold), ForeColor = Theme.TextMain, AutoSize = false, Size = new Size(320, 60), Location = new Point(15, 35) });
            
            var correctOpt = new Label { Text = $"Correct: {q.Options[q.CorrectIndex]}", Font = Theme.BodyFont, ForeColor = Theme.TextMuted, AutoSize = true, Location = new Point(15, 110) };
            card.Controls.Add(correctOpt);

            _flow.Controls.Add(card);
        }
    }

    private void AddQuestion()
    {
        // Simple mockup for adding a question (can be expanded into a proper modal)
        var q = new Question(_allQuestions.Count + 1, "General", "New Question?", new[] { "A", "B", "C", "D" }, 0);
        _allQuestions.Add(q);
        _repo.SaveQuestions(_allQuestions);
        RenderCards(_allQuestions);
    }
}
EOF

write src/ExamCore/Screens/SettingsView.cs << 'EOF'
using System;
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

        Controls.Add(new Label { Text = "Settings", Font = Theme.TitleFont, ForeColor = Theme.TextMain, AutoSize = true, Location = new Point(0, 0) });

        var settings = settingsRepo.Load();

        // Theme
        var themeLbl = new Label { Text = "Application Theme", Font = Theme.HeaderFont, ForeColor = Theme.TextMain, Location = new Point(0, 60), AutoSize = true };
        var themeToggle = new CheckBox { Text = "Enable Dark Mode", Checked = settings.IsDarkMode, Font = Theme.BodyFont, ForeColor = Theme.TextMain, Location = new Point(0, 90), AutoSize = true };
        themeToggle.CheckedChanged += (_, _) =>
        {
            settings = settings with { IsDarkMode = themeToggle.Checked };
            settingsRepo.Save(settings);
            MessageBox.Show("Theme updated. Please restart the application to apply completely.", "Theme Changed");
        };

        // Security
        var secLbl = new Label { Text = "Security & Data Lock", Font = Theme.HeaderFont, ForeColor = Theme.TextMain, Location = new Point(0, 140), AutoSize = true };
        var pwdLbl = new Label { Text = "File Lock Password (encrypts JSON test data)", Font = Theme.BodyFont, ForeColor = Theme.TextMuted, Location = new Point(0, 170), AutoSize = true };
        var pwdBox = new TextBox { PasswordChar = '*', Text = settings.FileLockPassword, Font = Theme.BodyFont, Location = new Point(0, 195), Width = 250 };
        var savePwdBtn = new Button { Text = "Save Password", Location = new Point(260, 193), Width = 120 };
        Theme.StylePrimaryButton(savePwdBtn);
        savePwdBtn.Click += (_, _) =>
        {
            settingsRepo.Save(settings with { FileLockPassword = pwdBox.Text });
            MessageBox.Show("Password set. Future saves will be encrypted.", "Success");
        };

        Controls.Add(themeLbl);
        Controls.Add(themeToggle);
        Controls.Add(secLbl);
        Controls.Add(pwdLbl);
        Controls.Add(pwdBox);
        Controls.Add(savePwdBtn);
    }
}
EOF

write src/ExamCore/Screens/LoginForm.cs << 'EOF'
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
EOF

echo "==> Program.cs (Wiring)"
write src/ExamCore/Program.cs << 'EOF'
using System;
using System.Drawing;
using System.Windows.Forms;
using ExamCore.Contracts;
using ExamCore.Core;
using ExamCore.Screens;
using ExamCore.Storage;

namespace ExamCore;

static class Program
{
    [STAThread]
    static void Main()
    {
        ApplicationConfiguration.Initialize();
        Application.SetDefaultVisualStylesMode(VisualStylesMode.Net11);

        var settingsRepo = new SettingsRepository();
        Theme.IsDark = settingsRepo.Load().IsDarkMode;

        var login = new LoginForm(settingsRepo);
        if (login.ShowDialog() != DialogResult.OK) return;

        if (login.IsTeacher)
        {
            var questionRepo = new JsonQuestionRepository(settingsRepo);
            var resultRepo = new JsonResultRepository();
            var shell = new MainShellForm("ExamCore Teacher Dashboard");

            // Logo (fallback if image not found)
            var logo = new PictureBox { Width = 200, Height = 80, Top = 20, Left = 20, SizeMode = PictureBoxSizeMode.Zoom };
            var logoPath = System.IO.Path.Combine(AppContext.BaseDirectory, "Data", "logo.png");
            if (System.IO.File.Exists(logoPath)) logo.Image = Image.FromFile(logoPath);
            else logo.Paint += (s, e) => e.Graphics.DrawString("EXAMCORE", new Font("Segoe UI", 16f, FontStyle.Bold), new SolidBrush(Theme.Accent), 0, 20);
            shell.SidePanel.Controls.Add(logo);

            // Spacer for logo
            var spacer = new Panel { Height = 100, Dock = DockStyle.Top };
            shell.SidePanel.Controls.Add(spacer);
            spacer.BringToFront();

            // Navigation
            shell.AddNavButton("Dashboard", () => ShowView(shell, new TeacherDashboardView(resultRepo)));
            shell.AddNavButton("Question Bank", () => ShowView(shell, new QuestionBankView(questionRepo)));
            shell.AddNavButton("Tests", () => ShowView(shell, new Label { Text = "Tests View (Under Construction)", ForeColor = Color.White, AutoSize = true }));
            shell.AddNavButton("Students", () => ShowView(shell, new Label { Text = "Students View (Under Construction)", ForeColor = Color.White, AutoSize = true }));
            shell.AddNavButton("Settings", () => ShowView(shell, new SettingsView(settingsRepo)));
            
            // Default view
            ShowView(shell, new TeacherDashboardView(resultRepo));
            Application.Run(shell);
        }
        else
        {
            // Student View
            var shell = new MainShellForm($"ExamCore Student - {login.LoggedInUser}");
            shell.AddNavButton("Available Tests", () => ShowView(shell, new Label { Text = "Available Tests (Under Construction)", ForeColor = Color.White, AutoSize = true }));
            shell.AddNavButton("Settings", () => ShowView(shell, new SettingsView(settingsRepo)));
            
            ShowView(shell, new Label { Text = $"Welcome, {login.LoggedInUser}!", Font = Theme.TitleFont, ForeColor = Color.White, AutoSize = true });
            Application.Run(shell);
        }
    }

    private static void ShowView(MainShellForm shell, Control view)
    {
        shell.ContentPanel.Controls.Clear();
        view.Dock = DockStyle.Fill;
        shell.ContentPanel.Controls.Add(view);
    }
}
EOF

echo "==> Creating sample data"
write src/ExamCore/Data/questions.json << 'EOF'
[
  { "id": 1, "topic": "C# Basics", "text": "Which C# keyword declares a value type?", "options": ["class", "struct", "interface", "record"], "correctIndex": 1 },
  { "id": 2, "topic": "Web", "text": "Which HTTP status code means Not Found?", "options": ["200", "301", "404", "500"], "correctIndex": 2 }
]
EOF

echo "==> Building..."
dotnet build
echo "==> Done! Run: dotnet run --project src/ExamCore"