using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.IO;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore.Screens;

public class MainShellForm : Form
{
    public Panel SidePanel { get; private set; }
    public FlowLayoutPanel NavPanel { get; private set; }
    public Panel ContentPanel { get; private set; }

    public MainShellForm(string title)
    {
        Text = title;
        WindowState = FormWindowState.Maximized;
        FormBorderStyle = FormBorderStyle.Sizable; 
        Theme.StyleForm(this);

        ContentPanel = new Panel { Dock = DockStyle.Fill, BackColor = Theme.BgMain, Padding = new Padding(30) };
        Controls.Add(ContentPanel);

        SidePanel = new Panel { Dock = DockStyle.Left, Width = 320, BackColor = Theme.BgPanel };
        var border = new Panel { Dock = DockStyle.Right, Width = 1, BackColor = Theme.Border };
        SidePanel.Controls.Add(border);

        NavPanel = new FlowLayoutPanel 
        { 
            Dock = DockStyle.Fill, 
            FlowDirection = FlowDirection.TopDown, 
            WrapContents = false, 
            AutoScroll = false,
            Padding = new Padding(0, 20, 0, 0)
        };
        SidePanel.Controls.Add(NavPanel);

        var headerPanel = new Panel { Dock = DockStyle.Top, Height = 140, BackColor = Theme.BgPanel };
        headerPanel.Paint += DrawSidebarBranding;
        SidePanel.Controls.Add(headerPanel);

        Controls.Add(SidePanel);
    }

    private void DrawSidebarBranding(object? sender, PaintEventArgs e)
    {
        var g = e.Graphics;
        g.SmoothingMode = SmoothingMode.AntiAlias;

        int circleSize = 80;
        int x = 20, y = 30;
        var circleRect = new Rectangle(x, y, circleSize, circleSize);
        
        using var brush = new SolidBrush(Theme.Accent);
        
        // Use Application.StartupPath to ensure it finds the file
        var logoPath = Path.Combine(Application.StartupPath, "Data", "logo.png");
        
        if (File.Exists(logoPath))
        {
            try
            {
                using var img = Image.FromFile(logoPath);
                using var path = new GraphicsPath();
                path.AddEllipse(circleRect);
                
                var state = g.Save();
                g.SetClip(path);
                g.DrawImage(img, circleRect);
                g.Restore(state);
                
                // Draw gold border
                g.DrawEllipse(new Pen(Theme.Accent, 4), circleRect);
            }
            catch
            {
                g.FillEllipse(brush, circleRect);
                g.DrawEllipse(new Pen(Theme.Accent, 4), circleRect);
                TextRenderer.DrawText(g, "EC", new Font("Segoe UI", 24f, FontStyle.Bold), circleRect, Color.Black, TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter);
            }
        }
        else
        {
            // Fallback if file is missing
            g.FillEllipse(brush, circleRect);
            g.DrawEllipse(new Pen(Theme.Accent, 4), circleRect);
            TextRenderer.DrawText(g, "EC", new Font("Segoe UI", 24f, FontStyle.Bold), circleRect, Color.Black, TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter);
        }

        // Draw Text "EXAMCORE"
        using var textFont = new Font("Segoe UI", 16f, FontStyle.Bold);
        using var textBrush = new SolidBrush(Theme.TextMain);
        g.DrawString("EXAMCORE", textFont, textBrush, x + circleSize + 15, y + 25);
    }

    public void AddNavButton(string text, Action onClick)
    {
        var btn = new Button { Text = text, Width = 319, Margin = new Padding(0, 0, 0, 5) };
        Theme.StyleNavButton(btn);
        btn.Click += (_, _) => onClick();
        NavPanel.Controls.Add(btn);
    }
}
