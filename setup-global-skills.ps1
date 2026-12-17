param(
  [string]$ProjectRoot = "D:\Tasks\My\Humanizer",
  [switch]$RemoveOldHumanizer
)

$GlobalSkillsDir = Join-Path $env:USERPROFILE ".gemini\config\skills"
$Skills = @(
  "article-translate",
  "humanizer-en-biztext",
  "humanizer-en-proza",
  "humanizer-en2de-biztext",
  "humanizer-en2de-proza",
  "humanizer-en2fr-biztext",
  "humanizer-en2fr-proza"
)

if (-not (Test-Path (Join-Path $ProjectRoot ".agents\skills"))) {
  Write-Error "Cannot find $ProjectRoot\.agents\skills. Move the project folder to $ProjectRoot first, or pass -ProjectRoot."
  exit 1
}

New-Item -ItemType Directory -Path $GlobalSkillsDir -Force | Out-Null

foreach ($skill in $Skills) {
  $target = Join-Path $ProjectRoot ".agents\skills\$skill"
  $link = Join-Path $GlobalSkillsDir $skill

  if (Test-Path $link) {
    Remove-Item $link -Force -Recurse
  }

  New-Item -ItemType Junction -Path $link -Target $target | Out-Null
  Write-Host "Linked $link -> $target"
}

if ($RemoveOldHumanizer) {
  $old = Join-Path $GlobalSkillsDir "humanizer"
  if (Test-Path $old) {
    Remove-Item $old -Force -Recurse
    Write-Host "Removed old global skill: $old"
  }
}

Write-Host "`nDone! Global skills installed in $GlobalSkillsDir."
