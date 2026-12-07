using System; using System.Drawing; using System.Windows.Forms; using ExamCore.Contracts;
namespace ExamCore.Screens;
public class StudentSettingsView : UserControl {
    public StudentSettingsView(ISettingsRepository settingsRepo) {
        Dock = DockStyle.Fill; BackColor = Theme.BgMain;
        
        var flow = new FlowLayoutPanel { Dock = DockStyle.Fill, FlowDirection = FlowDirection.TopDown, AutoScroll = true, WrapContents = false, Padding = new Padding(30) };
        Controls.Add(flow);

        flow.Controls.Add(new Label { Text = "My Profile", Font = Theme.TitleFont, ForeColor = Theme.TextMain, AutoSize = true, Margin = new Padding(0, 0, 0, 20) });
        
        var settings = settingsRepo.Load();

        flow.Controls.Add(new Label { Text = "Full Name", ForeColor = Theme.TextMain, AutoSize = true, Margin = new Padding(0, 10, 0, 5) });
        var nameBox = new TextBox { Location = new Point(0, 115), Width = 300, Font = Theme.BodyFont, Text = settings.LastStudentName, Margin = new Padding(0, 0, 0, 15) }; 
        flow.Controls.Add(nameBox);

        flow.Controls.Add(new Label { Text = "Phone Number", ForeColor = Theme.TextMain, AutoSize = true, Margin = new Padding(0, 10, 0, 5) });
        var phoneBox = new TextBox { Location = new Point(0, 185), Width = 300, Font = Theme.BodyFont, Text = settings.LastStudentPhone, Margin = new Padding(0, 0, 0, 20) }; 
        flow.Controls.Add(phoneBox);

        var saveBtn = new Button { Text = "💾 Save Changes" }; 
        Theme.StylePrimaryButton(saveBtn);
        saveBtn.Click += (_, _) => { 
            if (string.IsNullOrWhiteSpace(nameBox.Text)) return; 
            settingsRepo.Save(settings with { LastStudentName = nameBox.Text.Trim(), LastStudentPhone = phoneBox.Text.Trim() }); 
            MessageBox.Show("Profile Saved!"); 
        };
        flow.Controls.Add(saveBtn);
    }
}
