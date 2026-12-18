# Slavic exam trainer: one-step setup and start for Windows.
#
# Easiest: open PowerShell and paste this one line (no git, no download needed):
#
#     irm https://raw.githubusercontent.com/markhryt/slavic-prep/main/setup.ps1 | iex
#
# Or double-click "Start Trainer (Windows).bat" inside a copy of this folder.
#
# What it does: gets the trainer files if they are not here, installs Python if missing, sets up an
# AI grader if you want one (Antigravity or Codex), signs you in, checks that grading really works,
# and starts the trainer. If any step fails it says so and still opens the trainer.
# Run it again any time to start studying. To pick the grader without being asked, first run:
#     $env:GRADER = "agy"      (or "codex", or "none")

function Start-SlavicTrainer {
    $ErrorActionPreference = "Continue"
    $ProgressPreference = "SilentlyContinue"
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch { }
    $repoZip = "https://github.com/markhryt/slavic-prep/archive/refs/heads/main.zip"
    $url = "http://127.0.0.1:8765/"

    function Say($text) { Write-Host ""; Write-Host "== $text" -ForegroundColor Cyan }
    function Note($text) { Write-Host $text -ForegroundColor Yellow }
    function Have($name) { return [bool](Get-Command $name -ErrorAction SilentlyContinue) }

    function Refresh-Path {
        $machine = [Environment]::GetEnvironmentVariable("Path", "Machine")
        $user = [Environment]::GetEnvironmentVariable("Path", "User")
        $extra = "$env:LOCALAPPDATA\agy\bin;$env:APPDATA\npm;$env:ProgramFiles\nodejs;$env:USERPROFILE\.local\bin"
        $env:Path = "$env:Path;$machine;$user;$extra"
    }

    # Returns the command that runs a real Python 3 (not the Microsoft Store placeholder), or $null.
    function Find-Python {
        $candidates = @()
        if (Have "py") { $candidates += ,@("py", "-3") }
        if (Have "python") { $candidates += ,@("python") }
        foreach ($d in @("$env:LOCALAPPDATA\Programs\Python", "$env:ProgramFiles")) {
            if ($d -and (Test-Path $d)) {
                $found = Get-ChildItem -Path $d -Directory -Filter "Python3*" -ErrorAction SilentlyContinue
                foreach ($f in $found) {
                    $exe = Join-Path $f.FullName "python.exe"
                    if (Test-Path $exe) { $candidates += ,@($exe) }
                }
            }
        }
        foreach ($c in $candidates) {
            try {
                $rest = @()
                if ($c.Count -gt 1) { $rest = @($c[1..($c.Count - 1)]) }
                $out = & $c[0] @rest --version 2>&1 | Out-String
                if ($out -match "Python 3") { return ,$c }
            } catch { }
        }
        return $null
    }

    # Runs a grader the same way the trainer will (no window, output captured) and waits for "ready".
    function Test-Grader($commandLine, $seconds) {
        $out = Join-Path ([IO.Path]::GetTempPath()) ("slav-check-" + [Guid]::NewGuid().ToString("N") + ".txt")
        try {
            $p = Start-Process -FilePath "cmd.exe" -ArgumentList "/c $commandLine < NUL" -NoNewWindow -PassThru -RedirectStandardOutput $out -RedirectStandardError "$out.err"
            if (-not $p.WaitForExit($seconds * 1000)) {
                try { taskkill /T /F /PID $p.Id *> $null } catch { }
                return $false
            }
            $text = ""
            if (Test-Path $out) { $text = Get-Content -Raw -LiteralPath $out }
            return [bool]($text -match "ready")
        } catch {
            return $false
        } finally {
            Remove-Item -LiteralPath $out, "$out.err" -Force -ErrorAction SilentlyContinue
        }
    }

    function Open-Offline($folder) {
        Note "Opening the trainer without AI grading. Everything else works."
        Start-Process (Join-Path $folder "Slavic_Exam_Trainer.html")
    }

    Refresh-Path

    # ---------- 0. Trainer files ----------
    $here = $null
    if ($PSScriptRoot -and (Test-Path (Join-Path $PSScriptRoot "grade_server.py"))) {
        $here = $PSScriptRoot
    } elseif (Test-Path (Join-Path (Get-Location).Path "grade_server.py")) {
        $here = (Get-Location).Path
    } else {
        Say "Getting the trainer files"
        $target = Join-Path $HOME "slavic-prep"
        $tmp = Join-Path ([IO.Path]::GetTempPath()) ("slavic-prep-" + [Guid]::NewGuid().ToString("N"))
        try {
            New-Item -ItemType Directory -Path $tmp -Force | Out-Null
            $zip = Join-Path $tmp "repo.zip"
            Invoke-WebRequest -Uri $repoZip -OutFile $zip -UseBasicParsing
            Expand-Archive -LiteralPath $zip -DestinationPath $tmp -Force
            $src = Get-ChildItem -Path $tmp -Directory | Select-Object -First 1
            if (-not (Test-Path $target)) { New-Item -ItemType Directory -Path $target -Force | Out-Null }
            Copy-Item -Path (Join-Path $src.FullName "*") -Destination $target -Recurse -Force
            Write-Host "Trainer files are in $target"
        } catch {
            Note "Could not download the trainer files: $_"
        } finally {
            Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
        }
        if (-not (Test-Path (Join-Path $target "grade_server.py"))) {
            Note "Check your internet connection and paste the command again."
            return
        }
        $here = $target
    }
    Set-Location -LiteralPath $here

    # Already running? Then just open it.
    try {
        $ping = Invoke-WebRequest -Uri ($url + "api/ping") -UseBasicParsing -TimeoutSec 2
        if ($ping.StatusCode -eq 200) {
            Write-Host "The trainer is already running. Opening it in your browser."
            Start-Process $url
            return
        }
    } catch { }

    # Desktop shortcut for next time (skipped quietly if it cannot be made).
    try {
        $bat = Join-Path $here "Start Trainer (Windows).bat"
        $desktop = [Environment]::GetFolderPath("Desktop")
        if ($desktop -and (Test-Path $bat)) {
            $shell = New-Object -ComObject WScript.Shell
            $link = $shell.CreateShortcut((Join-Path $desktop "Slavic Exam Trainer.lnk"))
            $link.TargetPath = $bat
            $link.WorkingDirectory = $here
            $link.Save()
        }
    } catch { }

    # ---------- 1. Python ----------
    Say "Step 1 of 3: Python"
    $py = Find-Python
    if (-not $py) {
        if (Have "winget") {
            Write-Host "Python is not installed. Installing it now (this can take a minute)..."
            winget install -e --id Python.Python.3.12 --accept-package-agreements --accept-source-agreements
            Refresh-Path
            $py = Find-Python
        } else {
            Note "Python is not installed and this PC has no winget to install it automatically."
            Note "For AI grading later: install Python 3 from https://www.python.org/downloads/ and run this again."
        }
    }
    if (-not $py) {
        Note "Python is not available yet. If it was just installed, open a NEW PowerShell window and run this again."
        Open-Offline $here
        return
    }
    Write-Host "Python: OK"

    # ---------- 2. AI grader ----------
    Say "Step 2 of 3: AI grader (optional)"
    $grader = "$env:GRADER".ToLower()
    if ($grader -eq "antigravity") { $grader = "agy" }
    if (@("agy", "codex", "none") -notcontains $grader) {
        if (Have "agy") { $grader = "agy" }
        elseif (Have "codex") { $grader = "codex" }
        else {
            Write-Host "AI grading reads your written answers and gives a score and comments."
            Write-Host "  1 = Antigravity (uses your Google account)"
            Write-Host "  2 = Codex (uses your ChatGPT account)"
            Write-Host "  3 = None (you grade yourself against model answers)"
            $answer = ""
            while (@("1", "2", "3") -notcontains $answer) {
                $answer = "$(Read-Host 'Type 1, 2 or 3, then press Enter')".Trim()
            }
            if ($answer -eq "1") { $grader = "agy" } elseif ($answer -eq "2") { $grader = "codex" } else { $grader = "none" }
        }
    }

    if ($grader -eq "agy") {
        if (-not (Have "agy")) {
            Write-Host "Installing the Antigravity CLI..."
            try { Invoke-RestMethod "https://antigravity.google/cli/install.ps1" | Invoke-Expression }
            catch { Note "The Antigravity installer failed: $_" }
            Refresh-Path
        }
        if (Have "agy") {
            agy login --status *> $null
            if ($LASTEXITCODE -ne 0) {
                Write-Host "Sign in with your Google account in the browser window that opens, then come back here."
                agy login
            }
            Write-Host "Checking that Antigravity can grade (up to 2 minutes)..."
            if (Test-Grader 'agy -p "Reply with the single word: ready" --output-format json' 120) {
                Write-Host "Antigravity: OK"
            } else {
                Note "Antigravity is installed but did not answer when run in the background."
                Note "This is a known Antigravity problem on some PCs. To use Codex instead, run:"
                Note '    $env:GRADER = "codex"'
                Note "and then run this script again."
                $grader = "none"
            }
        } else {
            Note "Antigravity could not be installed."
            $grader = "none"
        }
    }
    elseif ($grader -eq "codex") {
        if (-not (Have "codex")) {
            if ((-not (Have "npm")) -and (Have "winget")) {
                Write-Host "Installing Node.js, which Codex needs..."
                winget install -e --id OpenJS.NodeJS.LTS --accept-package-agreements --accept-source-agreements
                Refresh-Path
            }
            if (Have "npm") {
                Write-Host "Installing the Codex CLI..."
                npm install -g "@openai/codex"
                Refresh-Path
            }
        }
        if (Have "codex") {
            codex login status *> $null
            if ($LASTEXITCODE -ne 0) {
                Write-Host "Sign in with your ChatGPT account in the browser window that opens, then come back here."
                codex login
            }
            Write-Host "Checking that Codex can grade (up to 2 minutes)..."
            if (Test-Grader 'codex exec --skip-git-repo-check "Reply with the single word: ready"' 120) {
                Write-Host "Codex: OK"
            } else {
                Note "Codex is installed but did not answer. Usually this means you are not signed in,"
                Note "or your ChatGPT plan does not include Codex. Run  codex login  and try again."
                $grader = "none"
            }
        } else {
            Note "Codex could not be installed."
            $grader = "none"
        }
    }
    if ($grader -eq "none") { Write-Host "Starting without AI grading: you grade yourself against the model answers." }

    # ---------- 3. Start ----------
    Say "Step 3 of 3: starting the trainer"
    Write-Host "Your browser will open at $url"
    Write-Host "Leave this window open while you study. Press Ctrl+C here to stop."
    Write-Host "Next time: double-click 'Slavic Exam Trainer' on your Desktop, or run this again."
    Write-Host ""
    $rest = @()
    if ($py.Count -gt 1) { $rest = @($py[1..($py.Count - 1)]) }
    & $py[0] @rest "grade_server.py" "--grader" $grader
    if ($LASTEXITCODE -ne 0) {
        Note "The trainer's helper stopped with an error (see above)."
        Open-Offline $here
    }
}

Start-SlavicTrainer
