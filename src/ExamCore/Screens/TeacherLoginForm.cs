using System; using System.Drawing; using System.Windows.Forms; using ExamCore.Contracts;
namespace ExamCore.Screens;
public class TeacherLoginForm : Form {
    public string LoggedInUser { get; private set; } = "";
    public TeacherLoginForm(ISettingsRepository settingsRepo) {
        Text = "Teacher Login"; ClientSize = new Size(400, 300); FormBorderStyle = FormBorderStyle.FixedDialog; StartPosition = FormStartPosition.CenterScreen; Theme.StyleForm(this); Theme.IsDark = true;
        Controls.Add(new Label { Text = "Teacher Login", Font = Theme.TitleFont, ForeColor = Theme.Accent, AutoSize = true, Location = new Point(30, 30) });
        var userBox = new TextBox { Location = new Point(30, 90), Width = 340, Font = Theme.BodyFont, PlaceholderText = "Username" };
        var passBox = new TextBox { Location = new Point(30, 130), Width = 340, Font = Theme.BodyFont, PlaceholderText = "Password", UseSystemPasswordChar = true };
        Controls.Add(userBox); Controls.Add(passBox);
        var loginBtn = new Button { Text = "Log In", Location = new Point(30, 190), Width = 160 }; Theme.StylePrimaryButton(loginBtn);
        loginBtn.Click += (_, _) => { LoggedInUser = userBox.Text; DialogResult = DialogResult.OK; Close(); }; Controls.Add(loginBtn);
        var cancelBtn = new Button { Text = "Cancel", Location = new Point(210, 190), Width = 160 }; Theme.StylePrimaryButton(cancelBtn);
        cancelBtn.Click += (_, _) => { DialogResult = DialogResult.Cancel; Close(); }; Controls.Add(cancelBtn);
    }
}
