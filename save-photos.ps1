# Saves every Unsplash photo into each site's images folder and updates the pages to use the saved copies.
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ProgressPreference = 'SilentlyContinue'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$failed = 0
Get-ChildItem -LiteralPath $PSScriptRoot -Directory | ForEach-Object {
  $site = $_.FullName
  $img = Join-Path $site 'images'
  New-Item -ItemType Directory -Force -Path $img | Out-Null
  Get-ChildItem -LiteralPath $site -Filter *.html | ForEach-Object {
    $html = [IO.File]::ReadAllText($_.FullName, $utf8)
    $urls = [regex]::Matches($html, 'https://images\.unsplash\.com/photo-[^"]+') | ForEach-Object { $_.Value } | Sort-Object -Unique
    foreach ($u in $urls) {
      $clean = $u.Replace('&amp;', '&')
      $id = [regex]::Match($clean, 'photo-([0-9a-f\-]+)').Groups[1].Value
      $w = [regex]::Match($clean, '[?&]w=(\d+)').Groups[1].Value
      $h = [regex]::Match($clean, '[?&]h=(\d+)').Groups[1].Value
      $name = "$id-${w}x$h.jpg"
      $file = Join-Path $img $name
      try {
        if (-not (Test-Path -LiteralPath $file)) {
          Invoke-WebRequest -Uri $clean.Replace('auto=format', 'fm=jpg') -OutFile $file -UseBasicParsing
          Write-Host "Saved $name"
        }
        $html = $html.Replace('"' + $u + '"', '"images/' + $name + '"')
      } catch { $failed++; Write-Host "Could not save $name, the page will keep using the online photo" }
    }
    [IO.File]::WriteAllText($_.FullName, $html, $utf8)
  }
}
Write-Host "Finished. Photos that failed: $failed"
