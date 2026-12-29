function strata {
  $ErrorActionPreference = 'Stop'
  $root = if ($env:STRATA_DATA_DIR) { $env:STRATA_DATA_DIR } else { Join-Path $env:LOCALAPPDATA 'Strata' }
  $launcher = Join-Path $root 'terminal/current/bin/strata.cmd'

  if (!(Test-Path -LiteralPath $launcher -PathType Leaf)) {
    $feed = 'https://github.com/Niko1221/Strata/releases/download/v0.2.44'
    $sha256 = '231b6323ecd99b42ac645056a9c5d162b2e1610ad6d4a8956b24de996c86dde9'
    $installer = Join-Path ([IO.Path]::GetTempPath()) "strata-$([guid]::NewGuid()).ps1"
    $previous = $env:STRATA_FEED, $env:STRATA_NO_PATH, $env:STRATA_INSTALL_TEST_TRUST
    try {
      Invoke-WebRequest -Uri "$feed/install.ps1" -OutFile $installer
      if ((Get-FileHash -LiteralPath $installer -Algorithm SHA256).Hash -ne $sha256) {
        throw 'Strata installer SHA256 mismatch.'
      }
      $env:STRATA_FEED = $feed
      $env:STRATA_NO_PATH = '1'
      $env:STRATA_INSTALL_TEST_TRUST = $null
      pwsh -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $installer
      if ($LASTEXITCODE -ne 0) { throw "Strata installer failed with exit code $LASTEXITCODE" }
    } finally {
      $env:STRATA_FEED, $env:STRATA_NO_PATH, $env:STRATA_INSTALL_TEST_TRUST = $previous
      Remove-Item -LiteralPath $installer -Force -ErrorAction SilentlyContinue
    }
  }

  & $launcher @args
}

Export-ModuleMember -Function strata
