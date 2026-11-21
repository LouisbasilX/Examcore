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
