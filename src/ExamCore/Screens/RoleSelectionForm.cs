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
