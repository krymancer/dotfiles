# PowerShell counterpart of the fish config. Managed by chezmoi;
# both $PROFILE files (PowerShell 7 and Windows PowerShell) dot-source this file.

# Tools installed by their own installers
foreach ($dir in "$HOME\.local\bin", "$HOME\.grok\bin", "$HOME\.railway\bin", "$HOME\.opencode\bin") {
    if ((Test-Path $dir) -and (($env:Path -split ';') -notcontains $dir)) { $env:Path = "$dir;$env:Path" }
}

if (Get-Command mise -ErrorAction SilentlyContinue) {
    # mise's on-cd hook needs PowerShell 7; in Windows PowerShell 5.1 skip its warning
    if ($PSVersionTable.PSVersion.Major -lt 7) { $env:MISE_PWSH_CHPWD_WARNING = 0 }
    (& mise activate pwsh) | Out-String | Invoke-Expression
}

if (Get-Command starship -ErrorAction SilentlyContinue) {
    Invoke-Expression (& starship init powershell)
}

# z <dir> / zi (interactive, uses fzf)
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& { (zoxide init powershell | Out-String) })
}

# Same eza aliases as fish
if (Get-Command eza -ErrorAction SilentlyContinue) {
    Remove-Item Alias:ls -Force -ErrorAction SilentlyContinue
    function ls { eza -al --color=always --group-directories-first --icons=always @args }
    function la { eza -a --color=always --group-directories-first --icons=always @args }
    function ll { eza -l --color=always --group-directories-first --icons=always @args }
    function lt { eza -aT --color=always --group-directories-first --icons=always @args }
}

if (Get-Command claude -ErrorAction SilentlyContinue) {
    function cc { claude --dangerously-skip-permissions @args }
}

if (Get-Command codex -ErrorAction SilentlyContinue) {
    function cx { codex --yolo @args }
}

if (Test-Path "$HOME\.kube\config-k3s") {
    $env:KUBECONFIG = "$HOME\.kube\config-k3s"
}
