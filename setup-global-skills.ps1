param(
  [string]$ProjectRoot = "D:\Tasks\My\Humanizer",
  [switch]$RemoveOldHumanizer
)

$GlobalSkillsDir = Join-Path $env:USERPROFILE ".gemini\config\skills"
$Skills = @(
  "humanizer-article",
  "humanizer-en-biztext",
  "humanizer-en-proza",
  "humanizer-en2de-biztext",
  "humanizer-en2de-proza",
  "humanizer-en2es-biztext",
  "humanizer-en2es-proza",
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
  $dest = Join-Path $GlobalSkillsDir $skill

  if (Test-Path $dest) {
    $item = Get-Item $dest -Force
    if ($item.LinkType) {
      [System.IO.Directory]::Delete($dest)
    } else {
      Remove-Item $dest -Force -Recurse
    }
  }

  Copy-Item -Path $target -Destination $dest -Recurse -Force
  Write-Host "Installed $dest (copied from $target)"
}

if ($RemoveOldHumanizer) {
  $old = Join-Path $GlobalSkillsDir "humanizer"
  if (Test-Path $old) {
    Remove-Item $old -Force -Recurse
    Write-Host "Removed old global skill: $old"
  }
}

Write-Host "`nDone! Global skills installed in $GlobalSkillsDir."

# Clean up renamed legacy skill if present
$legacyArticle = Join-Path $GlobalSkillsDir "article-translate"
if (Test-Path $legacyArticle) {
  $item = Get-Item $legacyArticle -Force
  if ($item.LinkType) { [System.IO.Directory]::Delete($legacyArticle) }
  else { Remove-Item $legacyArticle -Force -Recurse }
  Write-Host "Removed renamed legacy skill: $legacyArticle"
}
