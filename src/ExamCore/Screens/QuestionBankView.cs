using System; using System.Collections.Generic; using System.Drawing; using System.Linq; using System.Windows.Forms; using ExamCore.Contracts;
namespace ExamCore.Screens;
public class QuestionBankView : UserControl {
    private readonly IQuestionRepository _repo; private readonly FlowLayoutPanel _flow; private List<Question> _allQuestions;
    public QuestionBankView(IQuestionRepository repo) {
        _repo = repo; Dock = DockStyle.Fill; BackColor = Theme.BgMain;
        _flow = new FlowLayoutPanel { Dock = DockStyle.Fill, AutoScroll = true, BackColor = Theme.BgMain, Padding = new Padding(0, 10, 0, 0) }; Controls.Add(_flow);
        var topPanel = new Panel { Dock = DockStyle.Top, Height = 80, BackColor = Theme.BgMain };
        topPanel.Controls.Add(new Label { Text = "Question Bank", Font = Theme.TitleFont, ForeColor = Theme.TextMain, AutoSize = true, Location = new Point(0, 20) });
        var rightPanel = new FlowLayoutPanel { Dock = DockStyle.Right, Width = 450, FlowDirection = FlowDirection.LeftToRight, WrapContents = false, Padding = new Padding(0, 20, 0, 0) };
        var searchBox = new TextBox { Width = 220, Font = Theme.BodyFont, PlaceholderText = "Search questions...", Margin = new Padding(0, 8, 10, 0) };
        searchBox.TextChanged += (_, _) => Filter(searchBox.Text); rightPanel.Controls.Add(searchBox);
        var addBtn = new Button { Text = "+ Add Question" }; Theme.StylePrimaryButton(addBtn); addBtn.Click += (_, _) => AddQuestion(); rightPanel.Controls.Add(addBtn);
        topPanel.Controls.Add(rightPanel); Controls.Add(topPanel);
        _allQuestions = _repo.LoadQuestions().Where(q => q != null).ToList(); RenderCards(_allQuestions);
    }
    private void Filter(string term) { var f = string.IsNullOrWhiteSpace(term) ? _allQuestions : _allQuestions.Where(q => (q.Text?.Contains(term, StringComparison.OrdinalIgnoreCase) ?? false) || (q.Topic?.Contains(term, StringComparison.OrdinalIgnoreCase) ?? false)).ToList(); RenderCards(f); }
    private void RenderCards(List<Question> questions) {
        _flow.Controls.Clear(); if (questions.Count == 0) { _flow.Controls.Add(new Label { Text = "No questions found.", ForeColor = Theme.TextMuted, AutoSize = true, Margin = new Padding(10) }); return; }
        foreach (var q in questions) {
            var card = new Panel { Width = 380, Height = 190, BackColor = Theme.BgCard, Margin = new Padding(10), Padding = new Padding(15) };
            card.Controls.Add(new Label { Text = string.IsNullOrWhiteSpace(q.Topic) ? "GENERAL" : q.Topic.ToUpper(), Font = new Font("Segoe UI", 8f, FontStyle.Bold), ForeColor = Theme.Accent, AutoSize = true, Location = new Point(15, 15) });
            card.Controls.Add(new Label { Text = q.Text, Font = new Font("Segoe UI", 11f, FontStyle.Bold), ForeColor = Theme.TextMain, AutoSize = false, Size = new Size(320, 60), Location = new Point(15, 35) });
            var delBtn = new Button { Text = "🗑️ Delete", Location = new Point(250, 135) }; Theme.StylePrimaryButton(delBtn); delBtn.BackColor = Color.IndianRed; delBtn.ForeColor = Color.White;
            delBtn.Click += (_, _) => { if (MessageBox.Show("Delete?", "Confirm", MessageBoxButtons.YesNo) == DialogResult.Yes) { _allQuestions.RemoveAll(x => x.Id == q.Id); _repo.SaveQuestions(_allQuestions); RenderCards(_allQuestions); } };
            card.Controls.Add(delBtn); _flow.Controls.Add(card);
        }
    }
    private void AddQuestion() {
        using var editor = new QuestionEditorForm();
        if (editor.ShowDialog() == DialogResult.OK && editor.Result != null) {
            int nextId = _allQuestions.Count > 0 ? _allQuestions.Max(q => q.Id) + 1 : 1;
            _allQuestions.Add(editor.Result with { Id = nextId }); _repo.SaveQuestions(_allQuestions); RenderCards(_allQuestions);
        }
    }
}
public class QuestionEditorForm : Form {
    public Question? Result { get; private set; }
    public QuestionEditorForm(Question? existing = null) {
        Text = existing == null ? "Add Question" : "Edit Question"; ClientSize = new Size(500, 520); FormBorderStyle = FormBorderStyle.FixedDialog; StartPosition = FormStartPosition.CenterParent; Theme.StyleForm(this);
        Controls.Add(new Label { Text = "Topic", ForeColor = Theme.TextMain, Location = new Point(20, 20), AutoSize = true });
        var topicBox = new TextBox { Location = new Point(20, 45), Width = 440, Font = Theme.BodyFont }; Controls.Add(topicBox);
        Controls.Add(new Label { Text = "Question Text", ForeColor = Theme.TextMain, Location = new Point(20, 85), AutoSize = true });
        var textBox = new TextBox { Location = new Point(20, 110), Width = 440, Height = 60, Multiline = true, Font = Theme.BodyFont }; Controls.Add(textBox);
        var optionBoxes = new TextBox[4];
        for (int i = 0; i < 4; i++) { int y = 210 + (i * 40); Controls.Add(new Label { Text = $"{(char)('A' + i)})", ForeColor = Theme.TextMain, Location = new Point(20, y + 5), AutoSize = true }); optionBoxes[i] = new TextBox { Location = new Point(50, y), Width = 410, Font = Theme.BodyFont }; Controls.Add(optionBoxes[i]); }
        var correctCombo = new ComboBox { Location = new Point(20, 405), Width = 100, DropDownStyle = ComboBoxStyle.DropDownList, Font = Theme.BodyFont }; correctCombo.Items.AddRange(new object[] { "A", "B", "C", "D" }); correctCombo.SelectedIndex = 0; Controls.Add(correctCombo);
        var saveBtn = new Button { Text = "Save", Location = new Point(20, 450) }; Theme.StylePrimaryButton(saveBtn);
        saveBtn.Click += (_, _) => { if (string.IsNullOrWhiteSpace(textBox.Text) || optionBoxes.Any(o => string.IsNullOrWhiteSpace(o.Text))) { MessageBox.Show("Fill all fields."); return; } Result = new Question(existing?.Id ?? 0, topicBox.Text.Trim(), textBox.Text.Trim(), optionBoxes.Select(o => o.Text.Trim()).ToList(), correctCombo.SelectedIndex); DialogResult = DialogResult.OK; Close(); }; Controls.Add(saveBtn);
    }
}
