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
