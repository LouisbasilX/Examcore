using System;
using System.Drawing;
using System.Linq;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class TeacherStudentsView : UserControl
{
    public TeacherStudentsView(IResultRepository resultRepo)
    {
        Dock = DockStyle.Fill;
        BackColor = Theme.BgMain;

        // Use a TableLayoutPanel to completely lock the layout and prevent overlap
        var mainLayout = new TableLayoutPanel
        {
            Dock = DockStyle.Fill,
            ColumnCount = 1,
            RowCount = 2,
            BackColor = Theme.BgMain,
            Padding = new Padding(0)
        };
        mainLayout.RowStyles.Add(new RowStyle(SizeType.Absolute, 100f)); // Title Area
        mainLayout.RowStyles.Add(new RowStyle(SizeType.Percent, 100f)); // Table Area
        Controls.Add(mainLayout);

        // 1. Title Panel
        var titlePanel = new Panel { Dock = DockStyle.Fill, BackColor = Theme.BgMain };
        titlePanel.Controls.Add(new Label 
        { 
            Text = "Registered Students", 
            Font = Theme.TitleFont, 
            ForeColor = Theme.TextMain, 
            AutoSize = true, 
            Location = new Point(0, 20) 
        });
        mainLayout.Controls.Add(titlePanel, 0, 0);

        // 2. Table Panel (With Top Padding to push it down)
        var tablePanel = new Panel 
        { 
            Dock = DockStyle.Fill, 
            BackColor = Theme.BgMain, 
            Padding = new Padding(0, 20, 0, 0) // <--- PUSHES TABLE DOWN BY 20PX
        };
        mainLayout.Controls.Add(tablePanel, 0, 1);

        var results = resultRepo.LoadAll();
        if (results.Count == 0)
        {
            tablePanel.Controls.Add(new Label { Text = "No students yet.", ForeColor = Theme.TextMuted, AutoSize = true });
            return;
        }

        var stats = results
            .GroupBy(r => r.StudentName)
            .Select(g => new { Name = g.Key, Tests = g.Count(), Avg = g.Average(r => (double)r.Score / r.Total) * 100 })
            .OrderByDescending(s => s.Tests)
            .ToList();

        var grid = new DataGridView
        {
            Dock = DockStyle.Fill,
            ReadOnly = true,
            AllowUserToAddRows = false,
            AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
            BackgroundColor = Theme.BgMain,
            ForeColor = Theme.TextMain,
            GridColor = Theme.Border,
            BorderStyle = BorderStyle.None,
            RowHeadersVisible = false,
            
            // STRICT HEADER SETTINGS
            EnableHeadersVisualStyles = false,
            ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.DisableResizing,
            ColumnHeadersHeight = 50, // Fixed height
            RowTemplate = { Height = 45 }
        };

        // Explicitly set header colors with high contrast
        grid.ColumnHeadersDefaultCellStyle.BackColor = Color.FromArgb(40, 40, 40); // Noticeably lighter than background
        grid.ColumnHeadersDefaultCellStyle.ForeColor = Theme.TextMain;
        grid.ColumnHeadersDefaultCellStyle.Font = new Font("Segoe UI", 11f, FontStyle.Bold);
        grid.ColumnHeadersDefaultCellStyle.Alignment = DataGridViewContentAlignment.MiddleLeft;
        grid.ColumnHeadersDefaultCellStyle.Padding = new Padding(10, 0, 0, 0);

        // Explicitly set cell colors
        grid.DefaultCellStyle = new DataGridViewCellStyle
        {
            BackColor = Theme.BgCard,
            ForeColor = Theme.TextMain,
            SelectionBackColor = Theme.Accent,
            SelectionForeColor = Color.Black,
            Padding = new Padding(10, 0, 0, 0)
        };

        grid.Columns.Add("Name", "Student Name");
        grid.Columns.Add("Tests", "Tests Taken");
        grid.Columns.Add("Avg", "Average Score");

        foreach (var s in stats)
            grid.Rows.Add(s.Name, s.Tests, $"{s.Avg:F1}%");

        tablePanel.Controls.Add(grid);
    }
}
