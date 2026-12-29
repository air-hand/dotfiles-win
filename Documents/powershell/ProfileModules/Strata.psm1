function strata {
  $ErrorActionPreference = 'Stop'
  $archive = 'strata-control-0.1.96-windows-x86_64'
  $url = "https://github.com/Niko1221/Strata/releases/download/v0.2.44/$archive.zip"
  $sha256 = 'cd2e3e106de2966cc3253ea78a8e2ef0875873ea7d688e53c040b566c0d47a21'
  $root = Join-Path $HOME '.local/share/strata'
  $install = Join-Path $root $archive
  $launcher = Join-Path $install 'bin/strata.cmd'

  if (!(Test-Path -LiteralPath $launcher)) {
    $work = New-Item -ItemType Directory -Path (Join-Path $root ([guid]::NewGuid().ToString())) -Force
    try {
      $zip = Join-Path $work.FullName 'control.zip'
      $stage = Join-Path $work.FullName 'control'
      Invoke-WebRequest -Uri $url -OutFile $zip
      if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $sha256) {
        throw 'Strata Control SHA256 mismatch.'
      }
      Expand-Archive -LiteralPath $zip -DestinationPath $stage
      [System.IO.Directory]::Move($stage, $install)
    } finally {
      Remove-Item -LiteralPath $work.FullName -Recurse -Force
    }
  }

  & $launcher @args
}

Export-ModuleMember -Function strata
