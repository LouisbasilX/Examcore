using System;
using System.Drawing;
using System.Linq;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class TeacherDashboardView : UserControl
{
    public TeacherDashboardView(IResultRepository results, Action navigateToQuestions, Action navigateToTests, Action navigateToStudents)
    {
        Dock = DockStyle.Fill;
        BackColor = Theme.BgMain;

        // 1. Bottom Panel (Table)
        var bottomPanel = new Panel { Dock = DockStyle.Fill, BackColor = Theme.BgMain, Padding = new Padding(0, 30, 0, 0) };
        
        var grid = new DataGridView
        {
            Dock = DockStyle.Fill,
            ReadOnly = true, AllowUserToAddRows = false,
            AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
            BackgroundColor = Theme.BgMain, ForeColor = Theme.TextMain,
            GridColor = Theme.Border, BorderStyle = BorderStyle.None,
            RowHeadersVisible = false,
            AllowUserToResizeRows = false,
            SelectionMode = DataGridViewSelectionMode.FullRowSelect,
            
            ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.DisableResizing,
            ColumnHeadersHeight = 45,
            RowTemplate = { Height = 45 }
        };
        
        grid.ColumnHeadersDefaultCellStyle.BackColor = Theme.BgPanel;
        grid.ColumnHeadersDefaultCellStyle.ForeColor = Theme.TextMain;
        grid.ColumnHeadersDefaultCellStyle.Font = new Font("Segoe UI", 11f, FontStyle.Bold);
        grid.ColumnHeadersDefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleLeft;
        grid.EnableHeadersVisualStyles = false;

        grid.DefaultCellStyle = new DataGridViewCellStyle { 
            BackColor = Theme.BgCard, 
            ForeColor = Theme.TextMain, 
            SelectionBackColor = Theme.Accent, 
            SelectionForeColor = Color.Black,
            Padding = new Padding(10, 0, 10, 0),
            Alignment = DataGridViewContentAlignment.MiddleLeft
        };

        grid.Columns.Add("TestName", "Test Name");
        grid.Columns.Add("Name", "Student Name");
        grid.Columns.Add("Score", "Score");
        grid.Columns.Add("Time", "Time Used");
        grid.Columns.Add("Date", "Date");

        foreach (var r in results.LoadAll().OrderByDescending(x => x.TakenAt).Take(50))
            grid.Rows.Add(r.TestName, r.StudentName, $"{r.Score}/{r.Total}", r.TimeUsed.ToString(@"mm\:ss"), r.TakenAt.ToString("g"));

        // Spacer to push table down
        var spacer = new Panel { Dock = DockStyle.Top, Height = 20, BackColor = Theme.BgMain };
        var titleLabel = new Label { Text = "Recent Attempts", Font = Theme.HeaderFont, ForeColor = Theme.TextMain, Dock = DockStyle.Top, Height = 40 };

        // Add in reverse order for proper docking
        bottomPanel.Controls.Add(grid);
        bottomPanel.Controls.Add(spacer);
        bottomPanel.Controls.Add(titleLabel);
        
        Controls.Add(bottomPanel);

        // 2. Top Panel (Cards)
        var topPanel = new FlowLayoutPanel { Dock = DockStyle.Top, Height = 180, BackColor = Theme.BgMain, WrapContents = false, Padding = new Padding(0, 0, 0, 20) };
        topPanel.Controls.Add(CreateActionCard("Question Bank", "Manage", navigateToQuestions));
        topPanel.Controls.Add(CreateActionCard("Students", "View", navigateToStudents));
        topPanel.Controls.Add(CreateActionCard("Manage Tests", "Manage", navigateToTests));
        Controls.Add(topPanel);
    }

    private Panel CreateActionCard(string title, string buttonText, Action onClick)
    {
        var card = new Panel { Width = 280, Height = 140, BackColor = Theme.BgCard, Margin = new Padding(0, 0, 20, 0), Padding = new Padding(20) };
        var lbl = new Label { Text = title, Font = new Font("Segoe UI", 16f, FontStyle.Bold), ForeColor = Theme.Accent, Dock = DockStyle.Top, Height = 40 };
        var btn = new Button { Text = buttonText, Dock = DockStyle.Bottom, Height = 40 };
        Theme.StylePrimaryButton(btn);
        btn.Click += (_, _) => onClick();
        card.Controls.Add(lbl);
        card.Controls.Add(btn);
        return card;
    }
}
