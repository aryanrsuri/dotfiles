param(
    [Parameter(Mandatory)]
    [ValidateSet('CloseOthers', 'ResetLayout', 'MoveWorkspaceNext')]
    [string]$Action
)

$ErrorActionPreference = 'Stop'
$glaze = (Get-Command GlazeWM.exe -CommandType Application).Source

function Invoke-Glaze {
    param([string[]]$Arguments)
    $response = & $glaze @Arguments | ConvertFrom-Json
    if ($LASTEXITCODE -ne 0 -or -not $response.success) {
        throw "GlazeWM failed: $($response.error)"
    }
    $response.data
}

function Get-WorkspaceWindow {
    param($Container)
    foreach ($child in $Container.children) {
        if ($child.type -eq 'window') {
            $child
        } else {
            Get-WorkspaceWindow $child
        }
    }
}

$workspace = (Invoke-Glaze @('query', 'workspaces')).workspaces |
    Where-Object hasFocus | Select-Object -First 1
if (-not $workspace) { return }

if ($Action -eq 'MoveWorkspaceNext') {
    $monitors = @((Invoke-Glaze @('query', 'monitors')).monitors | Sort-Object x, y)
    if ($monitors.Count -lt 2) { return }
    $vertical = $monitors[0].x -eq $monitors[-1].x
    if ($workspace.parentId -eq $monitors[-1].id) {
        $direction = if ($vertical) { 'up' } else { 'left' }
        $steps = $monitors.Count - 1
    } else {
        $direction = if ($vertical) { 'down' } else { 'right' }
        $steps = 1
    }
    for ($step = 0; $step -lt $steps; $step++) {
        Invoke-Glaze @('command', '--id', $workspace.id, 'move-workspace', '--direction', $direction) | Out-Null
    }
    return
}

$windows = @(Get-WorkspaceWindow $workspace)
$focusedWindow = $windows | Where-Object hasFocus | Select-Object -First 1
if ($Action -eq 'CloseOthers') {
    if (-not $focusedWindow) { return }
    foreach ($window in $windows | Where-Object id -ne $focusedWindow.id) {
        Invoke-Glaze @('command', '--id', $window.id, 'close') | Out-Null
    }
    return
}

# Floating the tiles empties the split tree. Retile the same windows in workspace order.
$tiledWindows = @($windows | Where-Object { $_.state.type -eq 'tiling' })
$floatedWindows = @()
try {
    foreach ($window in $tiledWindows) {
        Invoke-Glaze @('command', '--id', $window.id, 'set-floating', '--centered=false') | Out-Null
        $floatedWindows += $window
    }
    $orientation = if ($workspace.width -ge $workspace.height) { 'horizontal' } else { 'vertical' }
    Invoke-Glaze @('command', '--id', $workspace.id, 'set-tiling-direction', $orientation) | Out-Null
} finally {
    foreach ($window in $floatedWindows) {
        try {
            Invoke-Glaze @('command', '--id', $window.id, 'set-tiling') | Out-Null
        } catch {
            Write-Warning $_.Exception.Message
        }
    }
    if ($focusedWindow) {
        Invoke-Glaze @('command', 'focus', '--container-id', $focusedWindow.id) | Out-Null
    }
}
