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
