using System;
using System.Drawing;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class StartScreenForm : Form
{
    public string StudentName { get; private set; } = "";
    public string StudentPhone { get; private set; } = "";

    public StartScreenForm()
    {
        Text = "New Student Details";
        ClientSize = new Size(400, 320);
        FormBorderStyle = FormBorderStyle.FixedDialog;
        StartPosition = FormStartPosition.CenterScreen;
        MaximizeBox = false;
        MinimizeBox = false;
        Theme.StyleForm(this);
        Theme.IsDark = true;

        Controls.Add(new Label { Text = "New Student Registration", Font = Theme.HeaderFont, ForeColor = Theme.Accent, AutoSize = true, Location = new Point(30, 30) });

        // Name Field
        Controls.Add(new Label { Text = "Full Name", ForeColor = Theme.TextMain, Location = new Point(30, 90), AutoSize = true });
        var nameBox = new TextBox { Location = new Point(30, 115), Width = 340, Font = Theme.BodyFont };
        Controls.Add(nameBox);

        // Phone Field
        Controls.Add(new Label { Text = "Phone Number", ForeColor = Theme.TextMain, Location = new Point(30, 160), AutoSize = true });
        var phoneBox = new TextBox { Location = new Point(30, 185), Width = 340, Font = Theme.BodyFont };
        Controls.Add(phoneBox);

        var startBtn = new Button { Text = "Continue", Location = new Point(30, 240), Width = 150, Height = 45 };
        Theme.StylePrimaryButton(startBtn);
        startBtn.Click += (_, _) =>
        {
            if (string.IsNullOrWhiteSpace(nameBox.Text) || string.IsNullOrWhiteSpace(phoneBox.Text))
            {
                MessageBox.Show("Please fill in both your name and phone number.", "Validation");
                return;
            }
            StudentName = nameBox.Text.Trim();
            StudentPhone = phoneBox.Text.Trim();
            DialogResult = DialogResult.OK;
            Close();
        };

        Controls.Add(startBtn);
    }
}
