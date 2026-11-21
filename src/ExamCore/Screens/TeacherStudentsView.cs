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

        var headerPanel = new Panel { Dock = DockStyle.Top, Height = 80, BackColor = Theme.BgMain };
        headerPanel.Controls.Add(new Label { Text = "Registered Students", Font = Theme.TitleFont, ForeColor = Theme.TextMain, AutoSize = true, Location = new Point(0, 20) });
        Controls.Add(headerPanel);

        // Push the table down by 40 pixels
        var contentPanel = new Panel { Dock = DockStyle.Fill, BackColor = Theme.BgMain, Padding = new Padding(0, 70, 0, 0) };
        Controls.Add(contentPanel);

        var results = resultRepo.LoadAll();

        if (results.Count == 0)
        {
            contentPanel.Controls.Add(new Label { Text = "No students have taken any tests yet.", Font = Theme.BodyFont, ForeColor = Theme.TextMuted, AutoSize = true, Location = new Point(10, 10) });
            return;
        }

        var studentStats = results
            .GroupBy(r => r.StudentName)
            .Select(g => new
            {
                Name = g.Key,
                TestsTaken = g.Count(),
                AverageScore = g.Average(r => (double)r.Score / r.Total) * 100
            })
            .OrderByDescending(s => s.TestsTaken)
            .ToList();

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
            ColumnHeadersHeight = 50,
            RowTemplate = { Height = 45 }
        };
        
        grid.ColumnHeadersDefaultCellStyle.BackColor = Theme.BgPanel;
        grid.ColumnHeadersDefaultCellStyle.ForeColor = Theme.TextMain;
        grid.ColumnHeadersDefaultCellStyle.Font = new Font("Segoe UI", 11f, FontStyle.Bold);
        grid.EnableHeadersVisualStyles = false;

        // THE DEFINITIVE FIX: Manually paint the header text
        grid.CellPainting += (s, e) =>
        {
            if (e.RowIndex == -1 && e.ColumnIndex >= 0)
            {
                e.PaintBackground(e.CellBounds, true);
                var text = grid.Columns[e.ColumnIndex].HeaderText;
                var font = grid.ColumnHeadersDefaultCellStyle.Font;
                var foreColor = grid.ColumnHeadersDefaultCellStyle.ForeColor;
                
                var textRect = new Rectangle(e.CellBounds.X + 10, e.CellBounds.Y, e.CellBounds.Width - 10, e.CellBounds.Height);
                TextRenderer.DrawText(e.Graphics, text, font, textRect, foreColor, TextFormatFlags.Left | TextFormatFlags.VerticalCenter | TextFormatFlags.EndEllipsis);
                e.Handled = true;
            }
        };

        grid.DefaultCellStyle = new DataGridViewCellStyle { 
            BackColor = Theme.BgCard, 
            ForeColor = Theme.TextMain, 
            SelectionBackColor = Theme.Accent, 
            SelectionForeColor = Color.Black,
            Padding = new Padding(10, 0, 10, 0), 
            Alignment = DataGridViewContentAlignment.MiddleLeft
        };

        grid.Columns.Add("Name", "Student Name");
        grid.Columns.Add("TestsTaken", "Tests Taken");
        grid.Columns.Add("AverageScore", "Average Score");

        foreach (var s in studentStats)
            grid.Rows.Add(s.Name, s.TestsTaken, $"{s.AverageScore:F1}%");

        contentPanel.Controls.Add(grid);
    }
}
