function Get-MayaLauncher {
  $root = if ($env:MAYA_ENGINE_HOME) { $env:MAYA_ENGINE_HOME } else { Join-Path $env:LOCALAPPDATA 'MayaEngine' }
  Join-Path $root 'bin/maya.cmd'
}

function maya {
  $ErrorActionPreference = 'Stop'
  $launcher = Get-MayaLauncher
  if (!(Test-Path -LiteralPath $launcher -PathType Leaf)) {
    $root = Split-Path (Split-Path $launcher)
    $uri = 'https://github.com/mw00/MayaEngine/releases/download/v2.0.3/MayaEngine-Setup-2.0.3-win-x64.exe'
    $sha256 = '3c02fe322e2cb356262aa7018d1a8c5c4011e9ef21dce21e35d243a6c9b614c1'
    $installer = Join-Path ([IO.Path]::GetTempPath()) "MayaEngine-$([guid]::NewGuid()).exe"
    try {
      Invoke-WebRequest -Uri $uri -OutFile $installer
      if ((Get-FileHash -LiteralPath $installer -Algorithm SHA256).Hash -ne $sha256) {
        throw 'MayaEngine installer SHA256 mismatch.'
      }
      $options = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /TASKS="" /DIR="{0}"' -f $root
      $setup = Start-Process -FilePath $installer -ArgumentList $options -Wait -PassThru
      if ($setup.ExitCode -ne 0) { throw "MayaEngine installer failed with exit code $($setup.ExitCode)" }
      if (!(Test-Path -LiteralPath $launcher -PathType Leaf)) { throw "Missing launcher: $launcher" }
    } finally {
      Remove-Item -LiteralPath $installer -Force -ErrorAction SilentlyContinue
    }
  }
  & $launcher @args
}

function Start-MayaEngine {
  # Scheduled launches must never install software or run the setup wizard.
  $launcher = Get-MayaLauncher
  if (!(Test-Path -LiteralPath $launcher -PathType Leaf)) { throw 'Run maya setup first.' }
  & $launcher launch --headless --no-browser --host 127.0.0.1 --port 8081 --strict-port
}

Export-ModuleMember -Function maya, Start-MayaEngine
