$env:EDITOR = 'nvim'
$env:VISUAL = 'nvim'

if (Get-Module -Name PSReadLine) {
    Set-PSReadLineOption -EditMode Vi
    Set-PSReadLineKeyHandler -ViMode Insert -Chord Ctrl+r -Function ReverseSearchHistory
}

function prompt {
    $location = Get-Location
    $path = $location.Path
    if ($path -eq $HOME) {
        $path = '~'
    } elseif ($path.StartsWith("$HOME\", [StringComparison]::OrdinalIgnoreCase)) {
        $path = '~' + $path.Substring($HOME.Length)
    }

    "${env:USERNAME}@$($env:COMPUTERNAME.ToLowerInvariant()):$($PSStyle.Bold)$($PSStyle.Foreground.BrightGreen)$path$($PSStyle.Reset)$ "
}

Set-Alias -Name vi -Value nvim
Set-Alias -Name g -Value git

function nv { nvim . }
function gs { git status -sb --porcelain }
function lg { git log --oneline --graph --decorate }
function workhorse { ssh.exe -t workhorse 'tmux new -As working' }
