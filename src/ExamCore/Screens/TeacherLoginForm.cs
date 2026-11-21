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
