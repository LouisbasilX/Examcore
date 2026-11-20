#!/usr/bin/env bash
# ExamCore skeleton. Run once from the repo root in Git Bash:
#   bash setup-skeleton.sh
# Safe to re-run: existing files are left alone.
set -e

echo "==> Checking for dotnet..."
if ! command -v dotnet >/dev/null 2>&1; then
  echo "ERROR: dotnet not found on PATH. Install the .NET SDK and try again."
  exit 1
fi
echo "dotnet version: $(dotnet --version)"

# ---------------------------------------------------------------------------
# 1. gitignore and solution
# ---------------------------------------------------------------------------
echo "==> Creating .gitignore (if missing)..."
if [ ! -f .gitignore ]; then
  dotnet new gitignore
else
  echo "    .gitignore already exists, skipping."
fi

echo "==> Creating solution ExamCore (if missing)..."
if [ ! -f ExamCore.sln ]; then
  dotnet new sln -n ExamCore --format sln
else
  echo "    ExamCore.sln already exists, skipping."
fi

# ---------------------------------------------------------------------------
# 2. Windows Forms app project
# ---------------------------------------------------------------------------
echo "==> Creating Windows Forms project src/ExamCore (if missing)..."
if [ ! -f src/ExamCore/ExamCore.csproj ]; then
  mkdir -p src/ExamCore
  if dotnet new winforms -n ExamCore -o src/ExamCore; then
    echo "    Created from the winforms template."
  else
    echo "    winforms template unavailable, writing the csproj by hand."
    cat > src/ExamCore/ExamCore.csproj << 'EOF'
<Project Sdk="Microsoft.NET.Sdk">

  <PropertyGroup>
    <OutputType>WinExe</OutputType>
    <TargetFramework>net8.0-windows</TargetFramework>
    <Nullable>enable</Nullable>
    <UseWindowsForms>true</UseWindowsForms>
    <ImplicitUsings>enable</ImplicitUsings>
    <EnableWindowsTargeting>true</EnableWindowsTargeting>
  </PropertyGroup>

</Project>
EOF
  fi
else
  echo "    src/ExamCore already exists, skipping project creation."
fi

echo "==> Removing template leftovers from the app project..."
rm -f src/ExamCore/Form1.cs src/ExamCore/Form1.Designer.cs src/ExamCore/Form1.resx

# Copy every Data/**/*.json into the build output. Only add the rule once.
if ! grep -q 'CopyToOutputDirectory' src/ExamCore/ExamCore.csproj; then
  echo "==> Adding Data/**/*.json copy rule to the app csproj..."
  tmpfile=$(mktemp)
  awk '
    /<\/Project>/ && !done {
      print "  <ItemGroup>"
      print "    <None Update=\"Data\\**\\*.json\">"
      print "      <CopyToOutputDirectory>PreserveNewest</CopyToOutputDirectory>"
      print "    </None>"
      print "  </ItemGroup>"
      print ""
      done = 1
    }
    { print }
  ' src/ExamCore/ExamCore.csproj > "$tmpfile"
  mv "$tmpfile" src/ExamCore/ExamCore.csproj
fi

if ! grep -q 'ExamCore\\ExamCore.csproj' ExamCore.sln && ! grep -q 'ExamCore/ExamCore.csproj' ExamCore.sln; then
  echo "==> Adding src/ExamCore to the solution..."
  dotnet sln ExamCore.sln add src/ExamCore/ExamCore.csproj
else
  echo "    src/ExamCore already in the solution, skipping."
fi

# ---------------------------------------------------------------------------
# 3. xUnit test project
# ---------------------------------------------------------------------------
echo "==> Creating xUnit project tests/ExamCore.Tests (if missing)..."
if [ ! -f tests/ExamCore.Tests/ExamCore.Tests.csproj ]; then
  mkdir -p tests
  dotnet new xunit -n ExamCore.Tests -o tests/ExamCore.Tests
else
  echo "    tests/ExamCore.Tests already exists, skipping project creation."
fi

echo "==> Removing template leftovers from the test project..."
rm -f tests/ExamCore.Tests/UnitTest1.cs

echo "==> Aligning the test TargetFramework with the app..."
APP_TFM=$(sed -n 's/.*<TargetFramework>\([^<]*\)<\/TargetFramework>.*/\1/p' src/ExamCore/ExamCore.csproj | head -1)
if [ -z "$APP_TFM" ]; then
  APP_TFM="net8.0-windows"
fi
echo "    App TargetFramework: $APP_TFM"

sed -i.bak "s|<TargetFramework>[^<]*</TargetFramework>|<TargetFramework>${APP_TFM}</TargetFramework>|" \
  tests/ExamCore.Tests/ExamCore.Tests.csproj
rm -f tests/ExamCore.Tests/ExamCore.Tests.csproj.bak

if ! grep -q 'EnableWindowsTargeting' tests/ExamCore.Tests/ExamCore.Tests.csproj; then
  sed -i.bak "s|<TargetFramework>${APP_TFM}</TargetFramework>|<TargetFramework>${APP_TFM}</TargetFramework>\n    <EnableWindowsTargeting>true</EnableWindowsTargeting>|" \
    tests/ExamCore.Tests/ExamCore.Tests.csproj
  rm -f tests/ExamCore.Tests/ExamCore.Tests.csproj.bak
fi

TEST_TFM=$(sed -n 's/.*<TargetFramework>\([^<]*\)<\/TargetFramework>.*/\1/p' tests/ExamCore.Tests/ExamCore.Tests.csproj | head -1)
echo "    Test TargetFramework: $TEST_TFM"
if [ "$TEST_TFM" != "$APP_TFM" ]; then
  echo "ERROR: test TFM ($TEST_TFM) does not match app TFM ($APP_TFM)"
  exit 1
fi
case "$TEST_TFM" in
  *-windows) ;;
  *) echo "ERROR: TargetFramework must end in -windows, got $TEST_TFM"; exit 1 ;;
esac

if ! grep -q 'ExamCore.Tests.csproj' ExamCore.sln; then
  echo "==> Adding tests/ExamCore.Tests to the solution..."
  dotnet sln ExamCore.sln add tests/ExamCore.Tests/ExamCore.Tests.csproj
else
  echo "    tests/ExamCore.Tests already in the solution, skipping."
fi

echo "==> Ensuring the test project references the app..."
if ! grep -q 'ExamCore.csproj' tests/ExamCore.Tests/ExamCore.Tests.csproj; then
  dotnet add tests/ExamCore.Tests/ExamCore.Tests.csproj reference src/ExamCore/ExamCore.csproj
else
  echo "    Reference already present, skipping."
fi

# ---------------------------------------------------------------------------
# 4. Empty folders
# ---------------------------------------------------------------------------
echo "==> Creating folders..."
for dir in \
  src/ExamCore/Core \
  src/ExamCore/Screens \
  src/ExamCore/Storage \
  src/ExamCore/Data \
  src/ExamCore/Contracts \
  docs/srs \
  docs/uml \
  docs/architecture \
  docs/test-log \
  docs/report
do
  mkdir -p "$dir"
  if [ ! -f "$dir/.gitkeep" ]; then
    # Contracts is not an empty folder; it gets real files below.
    if [ "$dir" != "src/ExamCore/Contracts" ]; then
      touch "$dir/.gitkeep"
    fi
  fi
done

# ---------------------------------------------------------------------------
# 5. Contracts.cs
# ---------------------------------------------------------------------------
echo "==> Writing Contracts/Contracts.cs..."
if [ ! -f src/ExamCore/Contracts/Contracts.cs ]; then
  cat > src/ExamCore/Contracts/Contracts.cs << 'EOF'
namespace ExamCore.Contracts;

public record Question(
    int Id,
    string Text,
    IReadOnlyList<string> Options,
    int CorrectIndex);

public record ExamResult(
    string StudentName,
    DateTime TakenAt,
    int Score,
    int Total,
    TimeSpan TimeUsed,
    bool AutoSubmitted);

public interface IQuestionRepository
{
    IReadOnlyList<Question> LoadQuestions();
}

public interface IResultRepository
{
    void Save(ExamResult result);
    IReadOnlyList<ExamResult> LoadAll();
}

public interface IStartScreen
{
    // Returns null if the user closes the screen without starting.
    string? ShowAndGetStudentName();
}

public interface IResultsScreen
{
    void Show(ExamResult result);
}

public interface IHistoryScreen
{
    void Show(IReadOnlyList<ExamResult> results);
}
EOF
else
  echo "    Contracts.cs already exists, skipping."
fi

# ---------------------------------------------------------------------------
# 6. Theme.cs
# ---------------------------------------------------------------------------
echo "==> Writing Contracts/Theme.cs..."
if [ ! -f src/ExamCore/Contracts/Theme.cs ]; then
  cat > src/ExamCore/Contracts/Theme.cs << 'EOF'
using System.Drawing;
using System.Windows.Forms;

namespace ExamCore.Contracts;

// Shared colours and a couple of helpers so every form looks the same.
public static class Theme
{
    public static readonly Color Gold = Color.FromArgb(0xD4, 0xAF, 0x37);
    public static readonly Color NearBlack = Color.FromArgb(0x11, 0x11, 0x11);
    public static readonly Color White = Color.White;
    public static readonly Color SoftGrey = Color.FromArgb(0xF0, 0xF0, 0xF0);
    public static readonly Color MutedGrey = Color.FromArgb(0x66, 0x66, 0x66);

    public static readonly Font TitleFont = new("Segoe UI", 18f, FontStyle.Bold);
    public static readonly Font BodyFont = new("Segoe UI", 11f, FontStyle.Regular);

    public static void StylePrimaryButton(Button button)
    {
        button.BackColor = Gold;
        button.ForeColor = NearBlack;
        button.FlatStyle = FlatStyle.Flat;
        button.FlatAppearance.BorderSize = 0;
        button.Font = BodyFont;
        button.Cursor = Cursors.Hand;
    }

    public static void StyleForm(Form form, bool darkBackground = true)
    {
        form.BackColor = darkBackground ? NearBlack : White;
        form.Font = BodyFont;
        form.StartPosition = FormStartPosition.CenterScreen;
    }
}
EOF
else
  echo "    Theme.cs already exists, skipping."
fi

# ---------------------------------------------------------------------------
# 7. Program.cs placeholder
# Overwrite only the template (it mentions Form1). Leave a real Program.cs alone.
# ---------------------------------------------------------------------------
echo "==> Writing Program.cs placeholder..."
if [ ! -f src/ExamCore/Program.cs ] || grep -q 'Form1' src/ExamCore/Program.cs; then
  cat > src/ExamCore/Program.cs << 'EOF'
using System.Drawing;
using System.Windows.Forms;
using ExamCore.Contracts;

namespace ExamCore;

static class Program
{
    [STAThread]
    static void Main()
    {
        ApplicationConfiguration.Initialize();

        var form = new Form
        {
            Text = "ExamCore",
            ClientSize = new Size(420, 260),
            FormBorderStyle = FormBorderStyle.FixedSingle,
            MaximizeBox = false
        };
        Theme.StyleForm(form, darkBackground: true);

        var title = new Label
        {
            Text = "ExamCore",
            Font = Theme.TitleFont,
            ForeColor = Theme.Gold,
            AutoSize = true,
            Location = new Point(40, 70)
        };

        var subtitle = new Label
        {
            Text = "Skeleton OK",
            Font = Theme.BodyFont,
            ForeColor = Theme.White,
            AutoSize = true,
            Location = new Point(40, 120)
        };

        form.Controls.Add(title);
        form.Controls.Add(subtitle);

        Application.Run(form);
    }
}
EOF
else
  echo "    Program.cs already exists, skipping."
fi

# ---------------------------------------------------------------------------
# 8. README.md
# ---------------------------------------------------------------------------
echo "==> Writing README.md..."
if [ ! -f README.md ]; then
  cat > README.md << 'EOF'
# ExamCore

ExamCore is an offline Windows Forms exam application built by a three-person student team. Students enter their name, answer multiple-choice questions loaded from local JSON files, receive a score, and can review past results. The application runs entirely offline and stores results on disk.

## Ownership and branches

| Area | Owner | Branch |
|------|-------|--------|
| Core/, Program.cs, *.csproj, tests/ | Onuamah | feature/onuamah-core |
| Screens/ | Oluchukwu | feature/oluchukwu-screens |
| Storage/, Data/ | Chidilibemma | feature/chidilibemma-storage |
| Contracts/ | Shared (changed only by agreement, merged by Onuamah) | — |
| docs/srs, docs/test-log, docs/report | Oluchukwu | — |
| docs/uml, docs/architecture | Chidilibemma | — |
EOF
else
  echo "    README.md already exists, skipping."
fi

# ---------------------------------------------------------------------------
# 9. CODEOWNERS
# ---------------------------------------------------------------------------
echo "==> Writing .github/CODEOWNERS..."
mkdir -p .github
if [ ! -f .github/CODEOWNERS ]; then
  cat > .github/CODEOWNERS << 'EOF'
# Ownership map – replace the placeholder handles with real GitHub usernames.

src/ExamCore/Core/              @ONUAMAH-GITHUB
src/ExamCore/Program.cs         @ONUAMAH-GITHUB
src/ExamCore/*.csproj           @ONUAMAH-GITHUB
tests/                          @ONUAMAH-GITHUB

src/ExamCore/Screens/           @OLUCHUKWU-GITHUB
docs/srs/                       @OLUCHUKWU-GITHUB
docs/test-log/                  @OLUCHUKWU-GITHUB
docs/report/                    @OLUCHUKWU-GITHUB

src/ExamCore/Storage/           @CHIDILIBEMMA-GITHUB
src/ExamCore/Data/              @CHIDILIBEMMA-GITHUB
docs/uml/                       @CHIDILIBEMMA-GITHUB
docs/architecture/              @CHIDILIBEMMA-GITHUB

src/ExamCore/Contracts/         @ONUAMAH-GITHUB @OLUCHUKWU-GITHUB @CHIDILIBEMMA-GITHUB
EOF
else
  echo "    CODEOWNERS already exists, skipping."
fi

# ---------------------------------------------------------------------------
# 10. Build and test
# ---------------------------------------------------------------------------
echo "==> Building solution..."
dotnet build

echo "==> Running tests..."
set +e
dotnet test --no-build
TEST_EXIT=$?
set -e
if [ "$TEST_EXIT" -ne 0 ]; then
  # A project with zero test methods is fine. A real failure is not.
  if ls tests/ExamCore.Tests/*.cs >/dev/null 2>&1; then
    echo "ERROR: tests failed with exit code $TEST_EXIT"
    exit "$TEST_EXIT"
  fi
  echo "    No test methods yet. Exit $TEST_EXIT is ok."
fi

echo "==> git status:"
git status || echo "(not a git repo, or git unavailable)"

echo ""
echo "==> Folder tree:"
if command -v tree >/dev/null 2>&1; then
  tree -a -I 'bin|obj|.git' --dirsfirst
else
  find . \( -path './.git' -o -path '*/bin' -o -path '*/obj' \) -prune -o -print | sort
fi

echo ""
echo "==> Skeleton setup complete."
echo "    When you are happy with it, delete this script before you commit."
