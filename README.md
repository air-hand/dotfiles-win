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

Open a new PowerShell 7 session after applying the dotfiles. `strata` reuses
`terminal\current\bin\strata.cmd` under `$env:STRATA_DATA_DIR` (default:
`$env:LOCALAPPDATA\Strata`). If missing, it verifies the SHA256 of the official
`install.ps1` and runs it without modifying the user PATH. Applying dotfiles
alone does not install models, start Strata or change the llama.cpp logon task.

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
```

### Scheduled tasks

With local LLM integration enabled, `strata-start` runs at user logon and
`strata-stop` is manual. Before the next logon, run `strata launch`, choose
**Save as preset, then launch** and name the preset `dotfiles`. Stop that
initial session before testing the tasks. If both servers use the same port,
disable one logon task in Task Scheduler (`llama-server` or `strata-start`).

```powershell
Start-ScheduledTask -TaskName strata-start
# Once the model has loaded:
strata launch --status
# When finished:
Start-ScheduledTask -TaskName strata-stop
```

The start task exits after launch. Check the server with `strata launch --status`,
not the task state. Run `strata launch --preset dotfiles --no-tui` in PowerShell
for diagnostics.
