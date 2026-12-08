
# ==========================================
# WINDOWS 11 VOLUME CONTROL GUI
# VPSAIDEV DIGITAL WORKS
# ==========================================

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Windows Core Audio API
$source = @'
using System;
using System.Runtime.InteropServices;

[ComImport, Guid("5CDF2C82-841E-4546-9722-0CF74078229A"),
InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IAudioEndpointVolume {
    int RegisterControlChangeNotify(IntPtr pNotify);
    int UnregisterControlChangeNotify(IntPtr pNotify);
    int GetChannelCount(out uint count);
    int SetMasterVolumeLevel(float level, Guid context);
    int SetMasterVolumeLevelScalar(float level, Guid context);
    int GetMasterVolumeLevel(out float level);
    int GetMasterVolumeLevelScalar(out float level);
    int SetChannelVolumeLevel(uint channel, float level, Guid context);
    int SetChannelVolumeLevelScalar(uint channel, float level, Guid context);
    int GetChannelVolumeLevel(uint channel, out float level);
    int GetChannelVolumeLevelScalar(uint channel, out float level);
    int SetMute([MarshalAs(UnmanagedType.Bool)] bool mute, Guid context);
    int GetMute(out bool mute);
}

[ComImport, Guid("D666063F-1587-4E43-81F1-B948E807363F"),
InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IMMDevice {
    int Activate(ref Guid iid, int clsCtx, IntPtr activationParams,
        [MarshalAs(UnmanagedType.IUnknown)] out object endpoint);
}

[ComImport, Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"),
InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IMMDeviceEnumerator {
    int EnumAudioEndpoints(int dataFlow, int stateMask, out IntPtr devices);
    int GetDefaultAudioEndpoint(int dataFlow, int role, out IMMDevice device);
}

[ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")]
class MMDeviceEnumerator {}

public class AudioControl {
    static IAudioEndpointVolume endpoint;

    public static void Initialize() {
        var enumerator = (IMMDeviceEnumerator)new MMDeviceEnumerator();
        IMMDevice device;
        Marshal.ThrowExceptionForHR(
            enumerator.GetDefaultAudioEndpoint(0, 1, out device));
        Guid iid = typeof(IAudioEndpointVolume).GUID;
        object obj;
        Marshal.ThrowExceptionForHR(device.Activate(ref iid, 23,
            IntPtr.Zero, out obj));
        endpoint = (IAudioEndpointVolume)obj;
    }

    public static int GetVolume() {
        float v;
        Marshal.ThrowExceptionForHR(endpoint.GetMasterVolumeLevelScalar(out v));
        return (int)Math.Round(v * 100);
    }

    public static void SetVolume(int value) {
        Marshal.ThrowExceptionForHR(endpoint.SetMasterVolumeLevelScalar(
            Math.Max(0, Math.Min(100, value)) / 100f, Guid.Empty));
    }

    public static bool GetMute() {
        bool m;
        Marshal.ThrowExceptionForHR(endpoint.GetMute(out m));
        return m;
    }

    public static void SetMute(bool mute) {
        Marshal.ThrowExceptionForHR(endpoint.SetMute(mute, Guid.Empty));
    }
}
'@

Add-Type -TypeDefinition $source

[AudioControl]::Initialize()

# Main window
$form = New-Object Windows.Forms.Form
$form.Text = "VPSAIDEV - Windows 11 Volume Control"
$form.Size = New-Object Drawing.Size(520,440)
$form.StartPosition = "CenterScreen"
$form.BackColor = [Drawing.Color]::FromArgb(24,27,35)
$form.ForeColor = [Drawing.Color]::White
$form.FormBorderStyle = "FixedSingle"
$form.MaximizeBox = $false

# Header
$title = New-Object Windows.Forms.Label
$title.Text = "VOLUME CONTROL"
$title.Font = New-Object Drawing.Font("Segoe UI",18,[Drawing.FontStyle]::Bold)
$title.ForeColor = [Drawing.Color]::FromArgb(0,190,255)
$title.Location = New-Object Drawing.Point(25,20)
$title.Size = New-Object Drawing.Size(450,40)
$form.Controls.Add($title)

$subtitle = New-Object Windows.Forms.Label
$subtitle.Text = "Windows 11 Audio Manager"
$subtitle.Location = New-Object Drawing.Point(28,62)
$subtitle.Size = New-Object Drawing.Size(400,25)
$subtitle.ForeColor = [Drawing.Color]::LightGray
$form.Controls.Add($subtitle)

# Volume percentage
$display = New-Object Windows.Forms.Label
$display.Text = "Volume: 50%"
$display.Font = New-Object Drawing.Font("Segoe UI",22,[Drawing.FontStyle]::Bold)
$display.Location = New-Object Drawing.Point(25,110)
$display.Size = New-Object Drawing.Size(440,45)
$display.TextAlign = "MiddleCenter"
$form.Controls.Add($display)

# Volume slider
$slider = New-Object Windows.Forms.TrackBar
$slider.Minimum = 0
$slider.Maximum = 100
$slider.Value = [AudioControl]::GetVolume()
$slider.TickFrequency = 10
$slider.Location = New-Object Drawing.Point(40,165)
$slider.Size = New-Object Drawing.Size(420,55)
$form.Controls.Add($slider)

# Update volume
function Update-Volume {
    $value = $slider.Value
    [AudioControl]::SetVolume($value)
    $display.Text = "Volume: $value%"
}

$slider.Add_ValueChanged({
    Update-Volume
})

# Button creator
function Add-Button($text,$x,$y,$w,$h,$action) {
    $button = New-Object Windows.Forms.Button
    $button.Text = $text
    $button.Location = New-Object Drawing.Point($x,$y)
    $button.Size = New-Object Drawing.Size($w,$h)
    $button.FlatStyle = "Flat"
    $button.FlatAppearance.BorderSize = 0
    $button.BackColor = [Drawing.Color]::FromArgb(0,120,190)
    $button.ForeColor = [Drawing.Color]::White
    $button.Font = New-Object Drawing.Font("Segoe UI",10)
    $button.Add_Click($action)
    $form.Controls.Add($button)
}

# Volume presets
Add-Button "25%" 35 240 95 40 {
    $slider.Value = 25
}

Add-Button "50%" 145 240 95 40 {
    $slider.Value = 50
}

Add-Button "75%" 255 240 95 40 {
    $slider.Value = 75
}

Add-Button "100%" 365 240 95 40 {
    $slider.Value = 100
}

# Volume down
Add-Button " -  DOWN" 55 300 150 45 {
    $slider.Value = [Math]::Max(0,$slider.Value - 5)
}

# Volume up
Add-Button " +  UP" 275 300 150 45 {
    $slider.Value = [Math]::Min(100,$slider.Value + 5)
}

# Mute button
$muteButton = New-Object Windows.Forms.Button
$muteButton.Text = "MUTE / UNMUTE"
$muteButton.Location = New-Object Drawing.Point(145,355)
$muteButton.Size = New-Object Drawing.Size(210,40)
$muteButton.BackColor = [Drawing.Color]::FromArgb(180,65,65)
$muteButton.ForeColor = [Drawing.Color]::White
$muteButton.FlatStyle = "Flat"
$muteButton.Add_Click({
    $muted = [AudioControl]::GetMute()
    [AudioControl]::SetMute(-not $muted)
    if (-not $muted) {
        $display.Text = "AUDIO MUTED"
    } else {
        $display.Text = "Volume: $($slider.Value)%"
    }
})
$form.Controls.Add($muteButton)

# Footer
$footer = New-Object Windows.Forms.Label
$footer.Text = "VPSAIDEV DIGITAL WORKS | POWERED BY POWERSHELL"
$footer.Location = New-Object Drawing.Point(35,400)
$footer.Size = New-Object Drawing.Size(440,20)
$footer.ForeColor = [Drawing.Color]::Gray
$footer.Font = New-Object Drawing.Font("Segoe UI",8)
$form.Controls.Add($footer)

# Display initial volume
Update-Volume

[void]$form.ShowDialog()
