param(
    [ValidateSet('Codex', 'Claude', 'VSCode', 'CustomAppId', 'CustomCommand')]
    [string]$Target = 'Codex',

    [string]$AppId,

    [string]$Command,

    [Parameter(Mandatory = $true)]
    [string]$OutputPath,

    [string]$WindowTitle = "OEM hotkey shim"
)

$knownTargets = @{
    Codex = 'OpenAI.Codex_2p2nqsd0c76g0!App'
}

if ($Target -eq 'CustomAppId' -and [string]::IsNullOrWhiteSpace($AppId)) {
    throw 'CustomAppId requires -AppId. Find AppIDs with: Get-StartApps'
}

if ($Target -eq 'CustomCommand' -and [string]::IsNullOrWhiteSpace($Command)) {
    throw 'CustomCommand requires -Command.'
}

if ($Target -eq 'Claude') {
    $claude = Get-StartApps | Where-Object { $_.Name -match 'Claude' } | Select-Object -First 1
    if (!$claude) {
        throw 'Claude was not found in Start Apps. Install Claude Desktop or use -Target CustomCommand.'
    }
    $AppId = $claude.AppID
}
elseif ($Target -eq 'VSCode') {
    $code = Get-Command code, code-insiders -ErrorAction SilentlyContinue | Select-Object -First 1
    if (!$code) {
        throw 'VS Code command was not found. Install VS Code or use -Target CustomCommand.'
    }
    $Command = $code.Source
    $Target = 'CustomCommand'
}
elseif ($knownTargets.ContainsKey($Target)) {
    $AppId = $knownTargets[$Target]
}

$isCommand = $Target -eq 'CustomCommand'
$escapedCommand = ($Command -replace '\\', '\\' -replace '"', '\"')
$escapedAppId = ($AppId -replace '\\', '\\' -replace '"', '\"')

$source = @"
using System;
using System.Diagnostics;
using System.Windows.Forms;

internal static class Program
{
    [STAThread]
    private static void Main()
    {
        try
        {
            bool isCommand = $($isCommand.ToString().ToLowerInvariant());
            if (isCommand)
            {
                Process.Start(new ProcessStartInfo
                {
                    FileName = "$escapedCommand",
                    UseShellExecute = true
                });
                return;
            }

            Process.Start(new ProcessStartInfo
            {
                FileName = "explorer.exe",
                Arguments = @"shell:AppsFolder\$escapedAppId",
                UseShellExecute = false,
                CreateNoWindow = true
            });
        }
        catch (Exception ex)
        {
            MessageBox.Show(
                "Unable to launch target app.\n\n" + ex.Message,
                "$WindowTitle",
                MessageBoxButtons.OK,
                MessageBoxIcon.Error);
        }
    }
}
"@

$dir = Split-Path -Parent $OutputPath
if ($dir) {
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
}

Add-Type `
    -TypeDefinition $source `
    -ReferencedAssemblies 'System.Windows.Forms' `
    -OutputAssembly $OutputPath `
    -OutputType WindowsApplication

Get-Item $OutputPath
