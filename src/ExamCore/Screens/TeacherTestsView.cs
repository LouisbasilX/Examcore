using System; using System.Drawing; using System.Linq; using System.Windows.Forms; using ExamCore.Contracts;
namespace ExamCore.Screens;
public class TeacherTestsView : UserControl {
    private readonly ITestRepository _testRepo; private readonly IQuestionRepository _questionRepo; private readonly FlowLayoutPanel _flow;
    
    public TeacherTestsView(ITestRepository testRepo, IQuestionRepository questionRepo) {
        _testRepo = testRepo; _questionRepo = questionRepo; Dock = DockStyle.Fill; BackColor = Theme.BgMain;
        
        // 1. Flow Panel FIRST (Fills remaining space)
        _flow = new FlowLayoutPanel { Dock = DockStyle.Fill, AutoScroll = true, BackColor = Theme.BgMain, Padding = new Padding(0, 10, 0, 0) }; 
        Controls.Add(_flow);
        
        // 2. Top Panel SECOND
        var topPanel = new Panel { Dock = DockStyle.Top, Height = 80, BackColor = Theme.BgMain };
        
        // Use a FlowLayoutPanel for the header so the button NEVER overlaps the text
        var headerFlow = new FlowLayoutPanel { Dock = DockStyle.Fill, FlowDirection = FlowDirection.LeftToRight, WrapContents = false, Padding = new Padding(0, 20, 0, 0) };
        headerFlow.Controls.Add(new Label { Text = "Manage Tests", Font = Theme.TitleFont, ForeColor = Theme.TextMain, AutoSize = true, Margin = new Padding(0, 0, 20, 0) });
        
        var addBtn = new Button { Text = "➕ Create Test" }; 
        Theme.StylePrimaryButton(addBtn); 
        addBtn.Click += (_, _) => CreateTest(); 
        headerFlow.Controls.Add(addBtn);
        
        topPanel.Controls.Add(headerFlow);
        Controls.Add(topPanel); 
        
        // 3. Add a spacer panel to push the cards down by 30px
        var spacer = new Panel { Dock = DockStyle.Top, Height = 30, BackColor = Theme.BgMain };
        Controls.Add(spacer);
        spacer.BringToFront();

        RenderTests();
    }
    
    private void RenderTests() {
        _flow.Controls.Clear(); var tests = _testRepo.LoadTests();
        if (tests.Count == 0) { _flow.Controls.Add(new Label { Text = "No tests created yet.", ForeColor = Theme.TextMuted, AutoSize = true, Margin = new Padding(10) }); return; }
        
        foreach (var t in tests) {
            // Increased height to 190 to prevent bottom chopping
            var card = new Panel { Width = 380, Height = 190, BackColor = Theme.BgCard, Margin = new Padding(10), Padding = new Padding(15) };
            card.Controls.Add(new Label { Text = t.Name, Font = new Font("Segoe UI", 14f, FontStyle.Bold), ForeColor = Theme.Accent, AutoSize = false, Size = new Size(350, 30), Location = new Point(15, 15) });
            
            int qCount = t.QuestionIds?.Count ?? 0;
            card.Controls.Add(new Label { Text = $"Topic: {t.Topic}\nTime: {t.DurationMinutes} mins\nQuestions: {qCount}", Font = Theme.BodyFont, ForeColor = Theme.TextMuted, AutoSize = false, Size = new Size(350, 80), Location = new Point(15, 55) });
            
            _flow.Controls.Add(card);
        }
    }
    
    private void CreateTest() {
        var questions = _questionRepo.LoadQuestions();
        if (questions.Count == 0) { MessageBox.Show("You need to add questions first."); return; }
        using var form = new CreateTestForm(questions);
        if (form.ShowDialog() == DialogResult.OK && form.NewTest != null) {
            var tests = _testRepo.LoadTests().ToList(); 
            var newTest = form.NewTest with { Id = tests.Count > 0 ? tests.Max(x => x.Id) + 1 : 1 };
            tests.Add(newTest); _testRepo.SaveTests(tests); RenderTests();
        }
    }
}

public class CreateTestForm : Form {
    public TestModel? NewTest { get; private set; }
    public CreateTestForm(System.Collections.Generic.IReadOnlyList<Question> availableQuestions) {
        Text = "Create New Test"; ClientSize = new Size(500, 600); FormBorderStyle = FormBorderStyle.FixedDialog; StartPosition = FormStartPosition.CenterParent; Theme.StyleForm(this);
        Controls.Add(new Label { Text = "Test Name", ForeColor = Theme.TextMain, Location = new Point(20, 20), AutoSize = true });
        var nameBox = new TextBox { Location = new Point(20, 45), Width = 440, Font = Theme.BodyFont }; Controls.Add(nameBox);
        Controls.Add(new Label { Text = "Topic", ForeColor = Theme.TextMain, Location = new Point(20, 85), AutoSize = true });
        var topicBox = new TextBox { Location = new Point(20, 110), Width = 440, Font = Theme.BodyFont }; Controls.Add(topicBox);
        Controls.Add(new Label { Text = "Duration (Minutes)", ForeColor = Theme.TextMain, Location = new Point(20, 150), AutoSize = true });
        var durationBox = new NumericUpDown { Location = new Point(20, 175), Width = 100, Minimum = 1, Maximum = 180, Value = 15, Font = Theme.BodyFont }; Controls.Add(durationBox);
        var clb = new CheckedListBox { Location = new Point(20, 220), Width = 440, Height = 280, CheckOnClick = true, Font = Theme.BodyFont, BackColor = Theme.BgCard, ForeColor = Theme.TextMain, BorderStyle = BorderStyle.None };
        foreach (var q in availableQuestions) clb.Items.Add(new QuestionItem(q)); Controls.Add(clb);
        var saveBtn = new Button { Text = "Save Test", Location = new Point(20, 520) }; Theme.StylePrimaryButton(saveBtn);
        saveBtn.Click += (_, _) => {
            if (string.IsNullOrWhiteSpace(nameBox.Text) || clb.CheckedItems.Count == 0) { MessageBox.Show("Name and at least 1 question required."); return; }
            NewTest = new TestModel(0, nameBox.Text.Trim(), topicBox.Text.Trim(), (int)durationBox.Value, clb.CheckedItems.Cast<QuestionItem>().Select(x => x.Q.Id).ToList());
            DialogResult = DialogResult.OK; Close();
        }; Controls.Add(saveBtn);
    }
    private class QuestionItem { public Question Q { get; } public QuestionItem(Question q) => Q = q; public override string ToString() => Q.Text; }
}
