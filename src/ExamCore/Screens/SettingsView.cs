using System; using System.Collections.Generic; using System.Drawing; using System.Windows.Forms; using ExamCore.Contracts;
namespace ExamCore.Screens;
public class SettingsView : UserControl {
    public SettingsView(ISettingsRepository settingsRepo) {
        Dock = DockStyle.Fill; BackColor = Theme.BgMain;
        
        var flow = new FlowLayoutPanel { Dock = DockStyle.Fill, FlowDirection = FlowDirection.TopDown, AutoScroll = true, WrapContents = false, Padding = new Padding(30) };
        Controls.Add(flow);

        flow.Controls.Add(new Label { Text = "Settings", Font = Theme.TitleFont, ForeColor = Theme.TextMain, AutoSize = true, Margin = new Padding(0, 0, 0, 20) });
        
        flow.Controls.Add(new Label { Text = "Security & Data Lock", Font = Theme.HeaderFont, ForeColor = Theme.TextMain, AutoSize = true, Margin = new Padding(0, 10, 0, 5) });
        flow.Controls.Add(new Label { Text = "File Lock Password (AES encrypts JSON data)", Font = Theme.BodyFont, ForeColor = Theme.TextMuted, AutoSize = true, Margin = new Padding(0, 0, 0, 5) });
        
        var pwdPanel = new FlowLayoutPanel { AutoSize = true, WrapContents = false };
        var pwdBox = new TextBox { PasswordChar = '*', Text = settingsRepo.Load().FileLockPassword, Font = Theme.BodyFont, Width = 250, Margin = new Padding(0, 5, 10, 0) }; 
        var saveBtn = new Button { Text = "Save Password" }; Theme.StylePrimaryButton(saveBtn);
        saveBtn.Click += (_, _) => { settingsRepo.Save(settingsRepo.Load() with { FileLockPassword = pwdBox.Text }); MessageBox.Show("Password Set."); }; 
        pwdPanel.Controls.Add(pwdBox); pwdPanel.Controls.Add(saveBtn);
        flow.Controls.Add(pwdPanel);

        flow.Controls.Add(new Label { Text = "Manage Teachers", Font = Theme.HeaderFont, ForeColor = Theme.TextMain, AutoSize = true, Margin = new Padding(0, 30, 0, 5) });
        
        var teacherPanel = new FlowLayoutPanel { AutoSize = true, WrapContents = false };
        var newUserBox = new TextBox { PlaceholderText = "Username", Font = Theme.BodyFont, Width = 150, Margin = new Padding(0, 5, 10, 0) }; 
        var newPassBox = new TextBox { PlaceholderText = "Password", Font = Theme.BodyFont, Width = 150, Margin = new Padding(0, 5, 10, 0) }; 
        var addTeacherBtn = new Button { Text = "Add Teacher" }; Theme.StylePrimaryButton(addTeacherBtn);
        addTeacherBtn.Click += (_, _) => { 
            if (string.IsNullOrWhiteSpace(newUserBox.Text)) return;
            var t = new List<TeacherAccount>(settingsRepo.LoadTeachers()); 
            t.Add(new TeacherAccount(newUserBox.Text.Trim(), newPassBox.Text.Trim())); 
            settingsRepo.SaveTeachers(t); 
            MessageBox.Show("Teacher Added."); 
        }; 
        teacherPanel.Controls.Add(newUserBox); teacherPanel.Controls.Add(newPassBox); teacherPanel.Controls.Add(addTeacherBtn);
        flow.Controls.Add(teacherPanel);
    }
}
