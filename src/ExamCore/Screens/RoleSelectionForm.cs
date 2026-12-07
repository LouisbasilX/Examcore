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
        ClientSize = new Size(460, 500);
        FormBorderStyle = FormBorderStyle.FixedDialog;
        StartPosition = FormStartPosition.CenterScreen;
        MaximizeBox = false;
        MinimizeBox = false;
        Theme.StyleForm(this);
        Theme.IsDark = true;

        // 1. Circular Logo
        var logoBox = new PictureBox
        {
            Width = 100, Height = 100,
            Location = new Point((ClientSize.Width - 100) / 2, 30),
            SizeMode = PictureBoxSizeMode.Zoom,
            BackColor = Color.Transparent
        };

        // THE FIX: Draw the gold border on top of the PictureBox
        logoBox.Paint += (s, e) => {
            e.Graphics.SmoothingMode = SmoothingMode.AntiAlias;
            using var pen = new Pen(Theme.Accent, 5); // 5px thick gold border
            // Draw slightly inset so the pen doesn't get clipped by the control edges
            e.Graphics.DrawEllipse(pen, 2.5f, 2.5f, logoBox.Width - 5f, logoBox.Height - 5f);
        };

        string logoPath = Path.Combine(Application.StartupPath, "Data", "logo.png");
        
        if (File.Exists(logoPath))
        {
            try {
                var img = Image.FromFile(logoPath);
                logoBox.Image = img;
                
                // Create a circular region so the image is perfectly round
                var path = new GraphicsPath();
                path.AddEllipse(0, 0, logoBox.Width, logoBox.Height);
                logoBox.Region = new Region(path);
            } 
            catch (Exception ex) {
                MessageBox.Show($"Found logo but failed to load: {ex.Message}");
            }
        }
        else
        {
            // If not found, show a gold circle with "EC"
            logoBox.Paint += (s, e) => {
                var g = e.Graphics;
                g.SmoothingMode = SmoothingMode.AntiAlias;
                g.FillEllipse(new SolidBrush(Theme.Accent), 2.5f, 2.5f, 95f, 95f);
                TextRenderer.DrawText(g, "EC", new Font("Segoe UI", 32f, FontStyle.Bold), new Rectangle(0,0,100,100), Color.Black, TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter);
            };
            
            // DEBUG POPUP: Tells you exactly where it looked
            MessageBox.Show($"Logo not found at this exact path:\n\n{logoPath}\n\nPlease make sure the file is named 'logo.png' and is inside the 'Data' folder.", "Debug Info", MessageBoxButtons.OK, MessageBoxIcon.Information);
        }

        Controls.Add(logoBox);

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

        // 3. Motto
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
        var studentBtn = new Button { Text = "Student", Location = new Point(50, 270), Width = 160, Height = 45 };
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
        var teacherBtn = new Button { Text = "Teacher", Location = new Point(250, 270), Width = 160, Height = 45 };
        Theme.StylePrimaryButton(teacherBtn);
        teacherBtn.Click += (_, _) => { SelectedRole = "Teacher"; DialogResult = DialogResult.OK; Close(); };
        Controls.Add(teacherBtn);

        // 6. Footer
        var footer = new Label
        {
            Text = "Group 11 · Powered by .NET 11",
            Font = new Font("Segoe UI", 9f, FontStyle.Regular),
            ForeColor = Color.DimGray,
            AutoSize = false,
            Width = ClientSize.Width,
            Height = 20,
            Location = new Point(0, 450),
            TextAlign = ContentAlignment.MiddleCenter
        };
        Controls.Add(footer);
    }
}
