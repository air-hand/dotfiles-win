# How to use

```ps1
git clone https://github.com/air-hand/dotfiles-win.git
cd dotfiles-win
pwsh -NoProfile -ExecutionPolicy Bypass -File .\bootstrap.ps1
```

```ps1
.\bootstrap.ps1
```

## Strata (Windows x64)

Open a new PowerShell 7 session after applying the dotfiles. The first `strata`
command downloads and verifies Strata Control (including its private Python)
under `$HOME\.local\share\strata`. Applying dotfiles alone does not install
Strata models, start Strata or change the llama.cpp logon task.

```powershell
strata --version
# Only if llama.cpp is running: release its GPU and RAM first.
Stop-ScheduledTask -TaskName llama-server
strata launch
```

Use the guided setup to choose a supported model, data drive and local access.
For WSL2 NAT, use the Windows-side WSL address and the configured llama.cpp
port (default `9999`) to reuse the WSL firewall rule when enabled. Require an
API key for non-loopback access.

```powershell
strata launch --status
strata launch --stop
# After confirming Strata has stopped, restore llama.cpp if used.
Start-ScheduledTask -TaskName llama-server
```
