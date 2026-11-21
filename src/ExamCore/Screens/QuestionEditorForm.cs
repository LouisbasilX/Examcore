using System;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class QuestionEditorForm : Form
{
    public Question? Result { get; private set; }

    public QuestionEditorForm(Question? existing = null)
    {
        Text = existing == null ? "Add New Question" : "Edit Question";
        ClientSize = new Size(500, 520);
        FormBorderStyle = FormBorderStyle.FixedDialog;
        StartPosition = FormStartPosition.CenterParent;
        MaximizeBox = false;
        MinimizeBox = false;
        Theme.StyleForm(this);

        Controls.Add(new Label { Text = "Topic", ForeColor = Theme.TextMain, Location = new Point(20, 20), AutoSize = true });
        var topicBox = new TextBox { Location = new Point(20, 45), Width = 440, Font = Theme.BodyFont };

        Controls.Add(new Label { Text = "Question Text", ForeColor = Theme.TextMain, Location = new Point(20, 85), AutoSize = true });
        var textBox = new TextBox { Location = new Point(20, 110), Width = 440, Height = 60, Multiline = true, Font = Theme.BodyFont };

        Controls.Add(new Label { Text = "Options", Font = Theme.HeaderFont, ForeColor = Theme.Accent, Location = new Point(20, 180), AutoSize = true });
        
        var optionBoxes = new TextBox[4];
        for (int i = 0; i < 4; i++)
        {
            int y = 210 + (i * 40);
            Controls.Add(new Label { Text = $"{(char)('A' + i)})", ForeColor = Theme.TextMain, Location = new Point(20, y + 5), AutoSize = true });
            optionBoxes[i] = new TextBox { Location = new Point(50, y), Width = 410, Font = Theme.BodyFont };
            Controls.Add(optionBoxes[i]);
        }

        Controls.Add(new Label { Text = "Correct Option", ForeColor = Theme.TextMain, Location = new Point(20, 380), AutoSize = true });
        var correctCombo = new ComboBox { Location = new Point(20, 405), Width = 100, DropDownStyle = ComboBoxStyle.DropDownList, Font = Theme.BodyFont };
        correctCombo.Items.AddRange(new object[] { "A", "B", "C", "D" });
        correctCombo.SelectedIndex = 0;

        Controls.Add(topicBox);
        Controls.Add(textBox);
        Controls.Add(correctCombo);

        // Populate if editing
        if (existing != null)
        {
            topicBox.Text = existing.Topic;
            textBox.Text = existing.Text;
            for (int i = 0; i < Math.Min(4, existing.Options.Count); i++) optionBoxes[i].Text = existing.Options[i];
            correctCombo.SelectedIndex = existing.CorrectIndex;
        }

        var saveBtn = new Button { Text = "Save Question", Location = new Point(20, 450) };
        Theme.StylePrimaryButton(saveBtn);
        saveBtn.Click += (_, _) =>
        {
            if (string.IsNullOrWhiteSpace(textBox.Text) || optionBoxes.Any(o => string.IsNullOrWhiteSpace(o.Text)))
            {
                MessageBox.Show("Please fill out the question text and all four options.", "Validation Error");
                return;
            }

            var opts = optionBoxes.Select(o => o.Text.Trim()).ToList();
            Result = new Question(existing?.Id ?? 0, topicBox.Text.Trim(), textBox.Text.Trim(), opts, correctCombo.SelectedIndex);
            DialogResult = DialogResult.OK;
            Close();
        };
        Controls.Add(saveBtn);
    }
}
