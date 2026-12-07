using System; using System.Drawing; using System.Windows.Forms; using ExamCore.Contracts; using ExamCore.Core; using ExamCore.Screens; using ExamCore.Storage;

namespace ExamCore;

static class Program {
    [STAThread] static void Main() {
        ApplicationConfiguration.Initialize(); Application.SetDefaultVisualStylesMode(VisualStylesMode.Net11);
        Application.SetUnhandledExceptionMode(UnhandledExceptionMode.CatchException);
        Application.ThreadException += (sender, e) => MessageBox.Show($"An unexpected error occurred:\n\n{e.Exception.Message}", "ExamCore Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
        
        var settingsRepo = new SettingsRepository(); Theme.IsDark = true;
        var roleForm = new RoleSelectionForm(settingsRepo); if (roleForm.ShowDialog() != DialogResult.OK) return;
        
        if (roleForm.SelectedRole == "Teacher") {
            var login = new TeacherLoginForm(settingsRepo); if (login.ShowDialog() != DialogResult.OK) return;
            var shell = new MainShellForm($"Teacher - {login.LoggedInUser}");
            var qr = new JsonQuestionRepository(settingsRepo); var tr = new JsonTestRepository(settingsRepo); var rr = new JsonResultRepository(settingsRepo);
            Action<Control> navTo = (view) => { shell.ContentPanel.Controls.Clear(); view.Dock = DockStyle.Fill; shell.ContentPanel.Controls.Add(view); };
            
            // Using unicode escapes to guarantee icons compile correctly
            shell.AddNavButton("\uD83D\uDCCA Dashboard", () => navTo(new TeacherDashboardView(rr, () => navTo(new QuestionBankView(qr)), () => navTo(new TeacherTestsView(tr, qr)), () => navTo(new TeacherStudentsView(rr)))));
            shell.AddNavButton("\uD83D\uDCDA Question Bank", () => navTo(new QuestionBankView(qr)));
            shell.AddNavButton("\uD83D\uDCDD Manage Tests", () => navTo(new TeacherTestsView(tr, qr)));
            shell.AddNavButton("\uD83D\uDC65 Students", () => navTo(new TeacherStudentsView(rr)));
            shell.AddNavButton("\u2699\uFE0F Settings", () => navTo(new SettingsView(settingsRepo)));
            
            navTo(new TeacherDashboardView(rr, () => navTo(new QuestionBankView(qr)), () => navTo(new TeacherTestsView(tr, qr)), () => navTo(new TeacherStudentsView(rr))));
            Application.Run(shell);
        } else {
            var shell = new MainShellForm($"Student - {roleForm.ActiveStudentName}");
            var qr = new JsonQuestionRepository(settingsRepo); var tr = new JsonTestRepository(settingsRepo); var rr = new JsonResultRepository(settingsRepo);
            
            shell.AddNavButton("\uD83D\uDCDD Available Tests", () => { shell.ContentPanel.Controls.Clear(); shell.ContentPanel.Controls.Add(new StudentTestsView(tr, qr, rr, roleForm.ActiveStudentName) { Dock = DockStyle.Fill }); });
            shell.AddNavButton("\uD83D\uDCDC My Results", () => { shell.ContentPanel.Controls.Clear(); shell.ContentPanel.Controls.Add(new StudentHistoryView(rr, tr, qr, roleForm.ActiveStudentName) { Dock = DockStyle.Fill }); });
            shell.AddNavButton("\u2699\uFE0F Settings", () => { shell.ContentPanel.Controls.Clear(); shell.ContentPanel.Controls.Add(new StudentSettingsView(settingsRepo) { Dock = DockStyle.Fill }); });
            
            shell.ContentPanel.Controls.Add(new StudentTestsView(tr, qr, rr, roleForm.ActiveStudentName) { Dock = DockStyle.Fill });
            Application.Run(shell);
        }
    }
}
