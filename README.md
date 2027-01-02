# How to use

```ps1
git clone https://github.com/air-hand/dotfiles-win.git
cd dotfiles-win
pwsh -NoProfile -ExecutionPolicy Bypass -File .\bootstrap.ps1
```

```ps1
.\bootstrap.ps1
```

## MayaEngine (Windows x64)

After `chezmoi apply`, open a new PowerShell 7 session. The first `maya`
command downloads the official v2.0.3 installer (about 1.37 GB), verifies
its pinned SHA256 and installs it per user. Subsequent calls reuse
`bin\maya.cmd` under `%LOCALAPPDATA%\MayaEngine`. For an existing custom
installation, set `MAYA_ENGINE_HOME` to its absolute install directory.
Applying dotfiles does not download MayaEngine or model weights.

```powershell
maya --version
maya paths
Get-PSDrive -PSProvider FileSystem
# Choose a drive with room for the weights; check the destination in setup.
maya setup --models-dir 'D:\MayaModels'
# Alternatively, link an existing compatible model folder with maya setup --model-dir <folder>.
maya launch --headless --no-browser --host 127.0.0.1 --port 8081 --strict-port --dry-run
Start-MayaEngine  # foreground; Ctrl+C to stop
```

In another PowerShell session:

```powershell
Invoke-RestMethod http://127.0.0.1:8081/v1/models
$env:WEREWOLF_ADDR = '127.0.0.1:8081'
# Set WEREWOLF_MODEL to the actual model ID returned above.
```

Use `Start-MayaEngine` rather than bare `maya launch` to avoid Strata's
usual port 8080. The helper fails if 8081 is busy. It does not open firewall
ports. Avoid running multiple large models on the same GPU: check the
`strata-start` and `llama-server` tasks and stop competing servers first.

With local LLM integration enabled, the `maya-engine` logon task is registered
but skips startup unless explicitly enabled. After testing the model manually:

```powershell
[Environment]::SetEnvironmentVariable('MAYA_ENGINE_AUTOSTART', '1', 'User')
# After the next logon, check the API above. To stop and opt out:
Stop-ScheduledTask -TaskName maya-engine
[Environment]::SetEnvironmentVariable('MAYA_ENGINE_AUTOSTART', $null, 'User')
```

For automatic startup, persist any custom `MAYA_ENGINE_HOME` as a user variable too.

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
