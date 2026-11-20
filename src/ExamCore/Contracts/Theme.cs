using System.Drawing;
using System.Windows.Forms;

namespace ExamCore.Contracts;

public static class Theme
{
    public static bool IsDark { get; set; } = true;

    public static Color BgMain => IsDark ? Color.FromArgb(18, 18, 18) : Color.FromArgb(245, 245, 245);
    public static Color BgPanel => IsDark ? Color.FromArgb(28, 28, 28) : Color.White;
    public static Color BgCard => IsDark ? Color.FromArgb(38, 38, 38) : Color.FromArgb(255, 255, 255);
    public static Color TextMain => IsDark ? Color.White : Color.Black;
    public static Color TextMuted => IsDark ? Color.Gray : Color.DimGray;
    public static Color Accent => Color.FromArgb(212, 175, 55);
    public static Color Border => IsDark ? Color.FromArgb(50, 50, 50) : Color.LightGray;

    public static readonly Font TitleFont = new("Segoe UI", 22f, FontStyle.Bold);
    public static readonly Font HeaderFont = new("Segoe UI", 14f, FontStyle.Bold);
    public static readonly Font BodyFont = new("Segoe UI", 11f, FontStyle.Regular);
    public static readonly Font NavFont = new("Segoe UI", 12f, FontStyle.Bold);

    public static void StyleForm(Form form)
    {
        form.BackColor = BgMain;
        form.ForeColor = TextMain;
        form.Font = BodyFont;
    }

    public static void StylePrimaryButton(Button btn)
    {
        btn.BackColor = Accent;
        btn.ForeColor = Color.Black;
        btn.FlatStyle = FlatStyle.Flat;
        btn.FlatAppearance.BorderSize = 0;
        btn.FlatAppearance.MouseOverBackColor = Color.FromArgb(230, 190, 70);
        btn.Font = new Font("Segoe UI", 10f, FontStyle.Bold);
        btn.Cursor = Cursors.Hand;
        btn.AutoSize = true;
        btn.AutoSizeMode = AutoSizeMode.GrowAndShrink;
        btn.Padding = new Padding(15, 8, 15, 8);
        btn.Margin = new Padding(0, 5, 10, 5);
    }

    public static void StyleNavButton(Button btn)
    {
        btn.BackColor = BgPanel;
        btn.ForeColor = TextMain;
        btn.FlatStyle = FlatStyle.Flat;
        btn.FlatAppearance.BorderSize = 0;
        btn.FlatAppearance.MouseOverBackColor = IsDark ? Color.FromArgb(45, 45, 45) : Color.FromArgb(230, 230, 230);
        btn.Font = NavFont;
        btn.TextAlign = ContentAlignment.MiddleLeft;
        btn.Padding = new Padding(20, 0, 0, 0);
        btn.Height = 55;
        btn.Cursor = Cursors.Hand;
    }
}
