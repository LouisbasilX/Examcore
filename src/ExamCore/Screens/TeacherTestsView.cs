using System;
using System.Drawing;
using System.Linq;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class TeacherTestsView : UserControl
{
    private readonly ITestRepository _testRepo;
    private readonly IQuestionRepository _questionRepo;
    private readonly FlowLayoutPanel _flow;

    public TeacherTestsView(ITestRepository testRepo, IQuestionRepository questionRepo)
    {
        _testRepo = testRepo;
        _questionRepo = questionRepo;
        Dock = DockStyle.Fill;
        BackColor = Theme.BgMain;

        // 1. Header Panel (Docks Top)
        var headerPanel = new Panel { Dock = DockStyle.Top, Height = 80, BackColor = Theme.BgMain };
        headerPanel.Controls.Add(new Label { Text = "Manage Tests", Font = Theme.TitleFont, ForeColor = Theme.TextMain, AutoSize = true, Location = new Point(0, 20) });

        var addBtn = new Button { Text = "➕ Create Test", Location = new Point(250, 22) };
        Theme.StylePrimaryButton(addBtn);
        addBtn.Click += (_, _) => CreateTest();
        headerPanel.Controls.Add(addBtn);

        // 2. Content Panel (Docks Fill, forces the flow panel to stay below the header)
        var contentPanel = new Panel { Dock = DockStyle.Fill, BackColor = Theme.BgMain };
        _flow = new FlowLayoutPanel { Dock = DockStyle.Fill, AutoScroll = true, BackColor = Theme.BgMain, Padding = new Padding(0, 10, 0, 0) };
        contentPanel.Controls.Add(_flow);

        // Add Content FIRST, then Header to ensure correct Z-order and Docking
        Controls.Add(contentPanel);
        Controls.Add(headerPanel);

        RenderTests();
    }

    private void RenderTests()
    {
        _flow.Controls.Clear();
        var tests = _testRepo.LoadTests();

        if (tests.Count == 0)
        {
            _flow.Controls.Add(new Label { Text = "No tests created yet.", ForeColor = Theme.TextMuted, AutoSize = true, Margin = new Padding(10) });
            return;
        }

        foreach (var t in tests)
        {
            var card = new Panel { Width = 380, Height = 190, BackColor = Theme.BgCard, Margin = new Padding(10), Padding = new Padding(15) };
            
            // AutoSize=false with explicit size prevents text from being chopped horizontally
            card.Controls.Add(new Label { Text = t.Name, Font = new Font("Segoe UI", 14f, FontStyle.Bold), ForeColor = Theme.Accent, AutoSize = false, Size = new Size(320, 30), Location = new Point(15, 15) });
            
            int qCount = t.QuestionIds?.Count ?? 0;
            card.Controls.Add(new Label { Text = $"Topic: {t.Topic}\nTime: {t.DurationMinutes} mins\nQuestions: {qCount}", Font = Theme.BodyFont, ForeColor = Theme.TextMuted, AutoSize = false, Size = new Size(320, 80), Location = new Point(15, 60) });
            
            _flow.Controls.Add(card);
        }
    }

    private void CreateTest()
    {
        var questions = _questionRepo.LoadQuestions();
        if (questions.Count == 0)
        {
            MessageBox.Show("You need to add questions to the bank first.", "Cannot Create Test");
            return;
        }

        using var form = new CreateTestForm(questions);
        if (form.ShowDialog() == DialogResult.OK && form.NewTest != null)
        {
            var tests = _testRepo.LoadTests().ToList();
            var newTest = form.NewTest with { Id = tests.Count > 0 ? tests.Max(x => x.Id) + 1 : 1 };
            tests.Add(newTest);
            _testRepo.SaveTests(tests);
            RenderTests();
        }
    }
}

// Modal for creating a test
public class CreateTestForm : Form
{
    public TestModel? NewTest { get; private set; }

    public CreateTestForm(System.Collections.Generic.IReadOnlyList<Question> availableQuestions)
    {
        Text = "Create New Test";
        ClientSize = new Size(500, 600);
        FormBorderStyle = FormBorderStyle.FixedDialog;
        StartPosition = FormStartPosition.CenterParent;
        MaximizeBox = false;
        Theme.StyleForm(this);

        Controls.Add(new Label { Text = "Test Name", ForeColor = Theme.TextMain, Location = new Point(20, 20), AutoSize = true });
        var nameBox = new TextBox { Location = new Point(20, 45), Width = 440, Font = Theme.BodyFont };
        Controls.Add(nameBox);

        Controls.Add(new Label { Text = "Topic", ForeColor = Theme.TextMain, Location = new Point(20, 85), AutoSize = true });
        var topicBox = new TextBox { Location = new Point(20, 110), Width = 440, Font = Theme.BodyFont };
        Controls.Add(topicBox);

        Controls.Add(new Label { Text = "Duration (Minutes)", ForeColor = Theme.TextMain, Location = new Point(20, 150), AutoSize = true });
        var durationBox = new NumericUpDown { Location = new Point(20, 175), Width = 100, Minimum = 1, Maximum = 180, Value = 15, Font = Theme.BodyFont };
        Controls.Add(durationBox);

        Controls.Add(new Label { Text = "Select Questions", Font = Theme.HeaderFont, ForeColor = Theme.Accent, Location = new Point(20, 220), AutoSize = true });
        
        var clb = new CheckedListBox { Location = new Point(20, 250), Width = 440, Height = 250, CheckOnClick = true, Font = Theme.BodyFont, BackColor = Theme.BgCard, ForeColor = Theme.TextMain, BorderStyle = BorderStyle.None };
        foreach (var q in availableQuestions)
            clb.Items.Add(new QuestionItem(q));
        Controls.Add(clb);

        var saveBtn = new Button { Text = "Save Test", Location = new Point(20, 520) };
        Theme.StylePrimaryButton(saveBtn);
        saveBtn.Click += (_, _) =>
        {
            if (string.IsNullOrWhiteSpace(nameBox.Text)) { MessageBox.Show("Name is required."); return; }
            var selectedIds = clb.CheckedItems.Cast<QuestionItem>().Select(x => x.Q.Id).ToList();
            if (selectedIds.Count == 0) { MessageBox.Show("Select at least one question."); return; }

            NewTest = new TestModel(0, nameBox.Text.Trim(), topicBox.Text.Trim(), (int)durationBox.Value, selectedIds);
            DialogResult = DialogResult.OK;
            Close();
        };
        Controls.Add(saveBtn);
    }

    private class QuestionItem
    {
        public Question Q { get; }
        public QuestionItem(Question q) => Q = q;
        public override string ToString() => Q.Text;
    }
}
