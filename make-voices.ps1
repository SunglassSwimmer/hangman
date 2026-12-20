# Makes the game's recorded voices with ElevenLabs.
#
# How to use (or just ask Claude to "make the voices"):
#   1. Save your ElevenLabs API key as the Windows environment variable ELEVENLABS_API_KEY.
#   2. Export the game's spoken lines: open the game, run spokenLines() and save the result as a JSON file.
#   3. Run:  powershell -ExecutionPolicy Bypass -File make-voices.ps1 -LinesFile lines.json
#
# It only makes recordings that don't exist yet, so running it again after adding words is cheap.
# The recordings go in the audio folder, with audio/manifest.js telling the game which file is which line.
param(
  [Parameter(Mandatory = $true)][string]$LinesFile,
  [string]$OutDir = ""
)
if (-not $OutDir) { $OutDir = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) "audio" } # the game's audio folder

# Who says what. Change a voice here (and delete that voice's files) to recast a character.
$VOICES = @{
  narrator = @{ id = "2OEeJcYw2f3bWMzzjVMU"; name = "Clara";     stability = 0.6;  style = 0.15 }  # letters, words, meanings
  klaus    = @{ id = "nzeAacJi50IvxcyDnMXa"; name = "Marshal";   stability = 0.45; style = 0.35 }
  gerard   = @{ id = "K8nDX2f6wjv6bCh5UeZi"; name = "Jamie";     stability = 0.45; style = 0.35 }
  margot   = @{ id = "AXdMgz6evoL7OPd7eU12"; name = "Elizabeth"; stability = 0.45; style = 0.35 }
  pip      = @{ id = "fjgAVa6FpNYGo4UpjqML"; name = "Ziggy";     stability = 0.45; style = 0.35 }
  herogirl = @{ id = "Pt5YrLNyu6d2s3s4CVMg"; name = "Lily";      stability = 0.7;  style = 0.1 }   # the kid's character, calm so it never grates
  heroboy  = @{ id = "Xb3zeLrTi6F4ziIcXdwk"; name = "Austin";    stability = 0.7;  style = 0.1 }
}
$MODEL = "eleven_multilingual_v2"
$FORMAT = "mp3_22050_32"  # small files, plenty for speech

$key = $env:ELEVENLABS_API_KEY
if (-not $key) { $key = [Environment]::GetEnvironmentVariable("ELEVENLABS_API_KEY", "User") }
if (-not $key) { $key = [Environment]::GetEnvironmentVariable("ELEVENLABS_API_KEY", "Machine") }
if (-not $key) { Write-Host "No ELEVENLABS_API_KEY found. See the 'Real Voices' guide, Step 3."; exit 1 }
$headers = @{ "xi-api-key" = $key }

New-Item -ItemType Directory -Force $OutDir | Out-Null
$lines = Get-Content $LinesFile -Raw -Encoding UTF8 | ConvertFrom-Json
$sha = [Security.Cryptography.SHA1]::Create()
function FileFor($who, $text) {
  $hash = ($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes("$who|$text")) | ForEach-Object { $_.ToString("x2") }) -join ""
  return "$who-" + $hash.Substring(0, 12) + ".mp3"
}

# What still needs making, and can we afford it?
$todo = @($lines | Where-Object { $VOICES.ContainsKey($_.who) -and -not (Test-Path (Join-Path $OutDir (FileFor $_.who $_.text))) })
$needed = ($todo | ForEach-Object { $_.text.Length } | Measure-Object -Sum).Sum
$sub = Invoke-RestMethod -Uri "https://api.elevenlabs.io/v1/user/subscription" -Headers $headers
$left = $sub.character_limit - $sub.character_count
Write-Host ("{0} lines in total, {1} to make (about {2:N0} characters). Credits left: {3:N0}." -f $lines.Count, $todo.Count, [int]$needed, $left)
if ($needed -gt $left) { Write-Host "Not enough credits for everything; making as many as possible." }

$made = 0; $failed = 0
foreach ($l in $todo) {
  $v = $VOICES[$l.who]
  $file = Join-Path $OutDir (FileFor $l.who $l.text)
  $body = @{ text = $l.text; model_id = $MODEL; voice_settings = @{ stability = $v.stability; similarity_boost = 0.8; style = $v.style } } | ConvertTo-Json -Depth 4
  for ($try = 1; $try -le 4; $try++) {
    try {
      Invoke-WebRequest -Uri ("https://api.elevenlabs.io/v1/text-to-speech/" + $v.id + "?output_format=$FORMAT") -Method Post `
        -Headers @{ "xi-api-key" = $key; "Accept" = "audio/mpeg" } -ContentType "application/json" `
        -Body ([Text.Encoding]::UTF8.GetBytes($body)) -OutFile $file -UseBasicParsing
      $made++
      break
    } catch {
      $status = 0; try { $status = [int]$_.Exception.Response.StatusCode } catch {}
      if (Test-Path $file) { Remove-Item $file -Force }
      if ($status -eq 429 -or $status -ge 500) { Start-Sleep -Seconds (3 * $try); continue }  # busy: wait and retry
      Write-Host ("FAILED ({0}): {1} | {2}" -f $status, $l.who, $l.text); $failed++
      if ($status -eq 401 -or $status -eq 402) { Write-Host "Stopping: the key was refused or credits ran out."; break }
      break
    }
  }
  if ($status -eq 401 -or $status -eq 402) { break }
  if (($made % 25) -eq 0 -and $made -gt 0) { Write-Host ("...{0} of {1} made" -f $made, $todo.Count) }
}

# The manifest: every line that has a recording
# (case-sensitive, so "Boooo!" and "BOOOO!" stay two different lines)
$manifest = New-Object System.Collections.Specialized.OrderedDictionary ([StringComparer]::Ordinal)
foreach ($l in ($lines | Sort-Object who, text)) {
  if (-not $VOICES.ContainsKey($l.who)) { continue }
  $name = FileFor $l.who $l.text
  if (Test-Path (Join-Path $OutDir $name)) { $manifest["$($l.who)|$($l.text)"] = $name }
}
$json = $manifest | ConvertTo-Json
[IO.File]::WriteAllText((Join-Path $OutDir "manifest.json"), $json, (New-Object Text.UTF8Encoding $false))
# The game loads manifest.js (the same list as a script), which works even when it's opened straight from the folder
[IO.File]::WriteAllText((Join-Path $OutDir "manifest.js"), "window.VOICE_CLIPS = $json;", (New-Object Text.UTF8Encoding $false))

# Recordings no line uses any more (a word was removed or reworded) are deleted, so the game doesn't carry dead weight
$used = @{}; foreach ($f in $manifest.Values) { $used[$f] = $true }
$stale = @(Get-ChildItem $OutDir -Filter *.mp3 | Where-Object { -not $used[$_.Name] })
if ($stale.Count -and $todo.Count -gt 0 -and $failed -eq 0) {
  $stale | Remove-Item -Force
  Write-Host ("Removed {0} recordings that are no longer used." -f $stale.Count)
}

$sub = Invoke-RestMethod -Uri "https://api.elevenlabs.io/v1/user/subscription" -Headers $headers
$size = (Get-ChildItem $OutDir -Filter *.mp3 | Measure-Object Length -Sum).Sum
Write-Host ("Done. Made {0}, failed {1}. {2} recordings in the manifest, {3:N1} MB. Credits used so far: {4:N0} of {5:N0}." -f $made, $failed, $manifest.Count, ($size / 1MB), $sub.character_count, $sub.character_limit)
