using System;
using System.Drawing;
using System.Windows.Forms;
using ExamCore.Contracts;
using ExamCore.Core;
using ExamCore.Screens;
using ExamCore.Storage;

namespace ExamCore;

static class Program
{
    [STAThread]
    static void Main()
    {
        // Manual initialization instead of ApplicationConfiguration
        Application.SetHighDpiMode(HighDpiMode.SystemAware);
        Application.EnableVisualStyles();
        Application.SetCompatibleTextRenderingDefault(false);
        Application.SetDefaultVisualStylesMode(VisualStylesMode.Net11);

        Application.SetUnhandledExceptionMode(UnhandledExceptionMode.CatchException);
        Application.ThreadException += (sender, e) =>
        {
            MessageBox.Show($"An unexpected error occurred:\n\n{e.Exception.Message}", "ExamCore Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
        };

        var settingsRepo = new SettingsRepository();
        Theme.IsDark = true;

        var roleForm = new RoleSelectionForm(settingsRepo);
        if (roleForm.ShowDialog() != DialogResult.OK) return;

        if (roleForm.SelectedRole == "Teacher")
        {
            var login = new TeacherLoginForm(settingsRepo);
            if (login.ShowDialog() != DialogResult.OK) return;

            var questionRepo = new JsonQuestionRepository(settingsRepo);
            var testRepo = new JsonTestRepository(settingsRepo);
            var resultRepo = new JsonResultRepository(settingsRepo);
            var shell = new MainShellForm($"ExamCore Teacher - {login.LoggedInUser}");

            Action<Control> navTo = (view) => ShowView(shell, view);
            
            shell.AddNavButton("📊 Dashboard", () => navTo(new TeacherDashboardView(resultRepo, 
                () => navTo(new QuestionBankView(questionRepo)), 
                () => navTo(new TeacherTestsView(testRepo, questionRepo)),
                () => navTo(new TeacherStudentsView(resultRepo)))));
            
            shell.AddNavButton("📚 Question Bank", () => navTo(new QuestionBankView(questionRepo)));
            shell.AddNavButton("📝 Manage Tests", () => navTo(new TeacherTestsView(testRepo, questionRepo)));
            shell.AddNavButton("👥 Students", () => navTo(new TeacherStudentsView(resultRepo)));
            shell.AddNavButton("⚙️ Settings", () => navTo(new SettingsView(settingsRepo)));
            
            navTo(new TeacherDashboardView(resultRepo, 
                () => navTo(new QuestionBankView(questionRepo)), 
                () => navTo(new TeacherTestsView(testRepo, questionRepo)),
                () => navTo(new TeacherStudentsView(resultRepo))));

            Application.Run(shell);
        }
        else
        {
            var questionRepo = new JsonQuestionRepository(settingsRepo);
            var testRepo = new JsonTestRepository(settingsRepo);
            var resultRepo = new JsonResultRepository(settingsRepo);
            var shell = new MainShellForm($"ExamCore Student - {roleForm.ActiveStudentName}");
            
            shell.AddNavButton("📝 Available Tests", () => ShowView(shell, new StudentTestsView(testRepo, questionRepo, resultRepo, roleForm.ActiveStudentName)));
            shell.AddNavButton("📜 My Results", () => ShowView(shell, new StudentHistoryView(resultRepo, testRepo, questionRepo, roleForm.ActiveStudentName)));
            shell.AddNavButton("⚙️ Settings", () => ShowView(shell, new StudentSettingsView(settingsRepo)));
            
            ShowView(shell, new StudentTestsView(testRepo, questionRepo, resultRepo, roleForm.ActiveStudentName));
            Application.Run(shell);
        }
    }

    private static void ShowView(MainShellForm shell, Control view)
    {
        shell.ContentPanel.Controls.Clear();
        view.Dock = DockStyle.Fill;
        shell.ContentPanel.Controls.Add(view);
    }
}
