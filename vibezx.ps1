
# VPSAIDEV AI LLM C++ STUDIO IDE
# Windows 11 - PowerShell 5.1+
# Requires g++ (MinGW-w64) or clang++

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

[System.Windows.Forms.Application]::EnableVisualStyles()

$script:CurrentFile = $null
$script:Compiler = "g++"
$script:ProcessOutput = ""

# MAIN WINDOW
$form = New-Object System.Windows.Forms.Form
$form.Text = "VPSAIDEV - AI LLM C++ Studio IDE"
$form.Size = New-Object System.Drawing.Size(1200,780)
$form.StartPosition = "CenterScreen"
$form.BackColor = [System.Drawing.Color]::FromArgb(30,30,30)
$form.ForeColor = [System.Drawing.Color]::White

# TOP TOOLBAR
$toolbar = New-Object System.Windows.Forms.Panel
$toolbar.Dock = "Top"
$toolbar.Height = 55
$toolbar.BackColor = [System.Drawing.Color]::FromArgb(45,45,48)
$form.Controls.Add($toolbar)

function Add-Button($name,$x,$action) {
    $b = New-Object System.Windows.Forms.Button
    $b.Text = $name
    $b.Location = New-Object System.Drawing.Point($x,10)
    $b.Size = New-Object System.Drawing.Size(105,34)
    $b.FlatStyle = "Flat"
    $b.ForeColor = [System.Drawing.Color]::White
    $b.BackColor = [System.Drawing.Color]::FromArgb(60,60,65)
    $b.Add_Click($action)
    $toolbar.Controls.Add($b)
}

# EDITOR
$editor = New-Object System.Windows.Forms.RichTextBox
$editor.Dock = "Fill"
$editor.BackColor = [System.Drawing.Color]::FromArgb(25,25,25)
$editor.ForeColor = [System.Drawing.Color]::FromArgb(220,220,220)
$editor.Font = New-Object System.Drawing.Font("Consolas",12)
$editor.AcceptsTab = $true
$editor.WordWrap = $false
$editor.Text = @'
#include <iostream>
using namespace std;

int main()
{
    cout << "Welcome to VPSAIDEV C++ IDE!" << endl;

    return 0;
}
'@

# OUTPUT CONSOLE
$output = New-Object System.Windows.Forms.RichTextBox
$output.Dock = "Bottom"
$output.Height = 170
$output.ReadOnly = $true
$output.BackColor = [System.Drawing.Color]::FromArgb(15,15,15)
$output.ForeColor = [System.Drawing.Color]::LightGreen
$output.Font = New-Object System.Drawing.Font("Consolas",10)

# SPLIT LAYOUT
$split = New-Object System.Windows.Forms.SplitContainer
$split.Dock = "Fill"
$split.Orientation = "Horizontal"
$split.SplitterDistance = 510
$split.BackColor = [System.Drawing.Color]::FromArgb(50,50,50)

$split.Panel1.Controls.Add($editor)
$split.Panel2.Controls.Add($output)
$form.Controls.Add($split)

function Log($message) {
    $output.AppendText("$message`r`n")
    $output.SelectionStart = $output.TextLength
    $output.ScrollToCaret()
}

function Save-Source {
    if (!$script:CurrentFile) {
        $dialog = New-Object System.Windows.Forms.SaveFileDialog
        $dialog.Filter = "C++ Files (*.cpp)|*.cpp|All Files (*.*)|*.*"
        if ($dialog.ShowDialog() -ne "OK") { return $false }
        $script:CurrentFile = $dialog.FileName
    }

    [IO.File]::WriteAllText(
        $script:CurrentFile,
        $editor.Text,
        [Text.UTF8Encoding]::new($false)
    )
    Log "Saved: $script:CurrentFile"
    return $true
}

function Compile-CPP {
    if (!(Save-Source)) { return }

    $compilerPath = Get-Command $script:Compiler -ErrorAction SilentlyContinue

    if (!$compilerPath) {
        Log "ERROR: $script:Compiler not found."
        Log "Install MinGW-w64 or LLVM and add it to PATH."
        return
    }

    $exe = [IO.Path]::ChangeExtension($script:CurrentFile,".exe")

    Log "Compiling C++ project..."

    $p = Start-Process -FilePath $compilerPath.Source `
        -ArgumentList @("-std=c++17","-Wall","-g",$script:CurrentFile,"-o",$exe) `
        -Wait -PassThru -NoNewWindow `
        -RedirectStandardOutput "$env:TEMP\vps_cpp_out.txt" `
        -RedirectStandardError "$env:TEMP\vps_cpp_err.txt"

    if (Test-Path "$env:TEMP\vps_cpp_out.txt") {
        Get-Content "$env:TEMP\vps_cpp_out.txt" |
            ForEach-Object { Log $_ }
    }

    if (Test-Path "$env:TEMP\vps_cpp_err.txt") {
        Get-Content "$env:TEMP\vps_cpp_err.txt" |
            ForEach-Object { Log $_ }
    }

    if ($p.ExitCode -eq 0) {
        Log "BUILD SUCCESSFUL!"
        Log "Executable: $exe"
        $script:LastExe = $exe
    } else {
        Log "BUILD FAILED! Exit code: $($p.ExitCode)"
    }
}

function Run-CPP {
    if (!$script:LastExe -or !(Test-Path $script:LastExe)) {
        Log "Compile the project first."
        return
    }

    Log "Running application..."
    Start-Process -FilePath $script:LastExe `
        -WorkingDirectory (Split-Path $script:LastExe)
}

function Open-CPP {
    $dialog = New-Object System.Windows.Forms.OpenFileDialog
    $dialog.Filter = "C++ Files (*.cpp;*.h;*.hpp)|*.cpp;*.h;*.hpp|All Files (*.*)|*.*"

    if ($dialog.ShowDialog() -eq "OK") {
        $script:CurrentFile = $dialog.FileName
        $editor.Text = [IO.File]::ReadAllText($dialog.FileName)
        Log "Opened: $script:CurrentFile"
    }
}

function New-CPP {
    $script:CurrentFile = $null
    $script:LastExe = $null
    $editor.Clear()
    $editor.Text = "#include <iostream>`r`nusing namespace std;`r`n`r`nint main() {`r`n    return 0;`r`n}"
    Log "New C++ project created."
}

function AI-Assistant {
    $question = [Microsoft.VisualBasic.Interaction]::InputBox(
        "Describe your C++ programming problem:",
        "AI LLM Assistant",
        "Explain this C++ code"
    )

    if (!$question) { return }

    Log "AI REQUEST: $question"
    Log "AI API integration is not configured."
    Log "Connect an LLM API endpoint to enable live AI responses."
}

# MENU BUTTONS
Add-Button "NEW" 10 { New-CPP }
Add-Button "OPEN" 120 { Open-CPP }
Add-Button "SAVE" 230 { Save-Source | Out-Null }
Add-Button "BUILD" 340 { Compile-CPP }
Add-Button "RUN" 450 { Run-CPP }
Add-Button "AI ASSIST" 560 { AI-Assistant }
Add-Button "CLEAR" 670 { $output.Clear() }

# STATUS BAR
$status = New-Object System.Windows.Forms.StatusStrip
$status.BackColor = [System.Drawing.Color]::FromArgb(45,45,48)

$statusLabel = New-Object System.Windows.Forms.ToolStripStatusLabel
$statusLabel.Text = "VPSAIDEV | C++17 | Windows 11 | Ready"
$status.ForeColor = [System.Drawing.Color]::White
$status.Items.Add($statusLabel) | Out-Null

$form.Controls.Add($status)
$status.BringToFront()

$form.Add_Shown({
    Log "Welcome to VPSAIDEV AI LLM C++ Studio IDE."
    Log "Ready for C++ development."
    Log "Compiler: $script:Compiler"
})

[void]$form.ShowDialog()
