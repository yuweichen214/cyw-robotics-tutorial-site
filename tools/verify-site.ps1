$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$requiredFiles = @(
  "index.html",
  "learning-path.html",
  "courses.html",
  "projects.html",
  "resources.html",
  "assets/styles.css",
  "assets/app.js"
)

$failures = New-Object System.Collections.Generic.List[string]

foreach ($file in $requiredFiles) {
  $path = Join-Path $root $file
  if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
    $failures.Add("Missing required file: $file")
  }
}

$pages = @(
  "index.html",
  "learning-path.html",
  "courses.html",
  "projects.html",
  "resources.html"
)

foreach ($page in $pages) {
  $path = Join-Path $root $page
  if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
    continue
  }

  $html = Get-Content -LiteralPath $path -Raw -Encoding UTF8

  if ($html -notmatch 'assets/styles\.css') {
    $failures.Add("$page does not reference assets/styles.css")
  }

  if ($html -notmatch 'assets/app\.js') {
    $failures.Add("$page does not reference assets/app.js")
  }

  foreach ($target in $pages) {
    if ($html -notmatch [Regex]::Escape($target)) {
      $failures.Add("$page does not link to $target")
    }
  }
}

$expectedMarkers = @{
  "index.html" = @("机器人硬件开发", "学习路径", "项目实战")
  "learning-path.html" = @("认识机器人", "编程基础", "综合项目")
  "courses.html" = @("课程章节", "传感器", "调试方法")
  "projects.html" = @("避障小车逻辑模拟", "巡线机器人算法", "环境监测机器人")
  "resources.html" = @("术语表", "仿真工具", "下一步学习路线")
}

foreach ($entry in $expectedMarkers.GetEnumerator()) {
  $path = Join-Path $root $entry.Key
  if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
    continue
  }

  $html = Get-Content -LiteralPath $path -Raw -Encoding UTF8
  foreach ($marker in $entry.Value) {
    if (-not $html.Contains($marker)) {
      $failures.Add("$($entry.Key) missing content marker: $marker")
    }
  }
}

if ($failures.Count -gt 0) {
  Write-Host "Site verification failed:" -ForegroundColor Red
  foreach ($failure in $failures) {
    Write-Host " - $failure" -ForegroundColor Red
  }
  exit 1
}

Write-Host "Site verification passed: required files, links, assets, and content markers are present." -ForegroundColor Green
