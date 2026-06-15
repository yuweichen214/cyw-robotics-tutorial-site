$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$pageDefinitions = @(
  [pscustomobject]@{ File = "index.html"; Markers = @("机器人硬件开发", "学习路径", "项目实战") }
  [pscustomobject]@{ File = "learning-path.html"; Markers = @("认识机器人", "编程基础", "综合项目") }
  [pscustomobject]@{ File = "courses.html"; Markers = @("课程章节", "传感器", "调试方法") }
  [pscustomobject]@{ File = "projects.html"; Markers = @("避障小车逻辑模拟", "巡线机器人算法", "环境监测机器人") }
  [pscustomobject]@{ File = "resources.html"; Markers = @("术语表", "仿真工具", "下一步学习路线") }
)

$pages = $pageDefinitions.File
$requiredFiles = $pages + @("assets/styles.css", "assets/app.js")
$failures = New-Object System.Collections.Generic.List[string]

function Get-HtmlForReferenceChecks {
  param (
    [string]$Html
  )

  $options = [System.Text.RegularExpressions.RegexOptions]::IgnoreCase -bor [System.Text.RegularExpressions.RegexOptions]::Singleline
  $htmlWithoutComments = [Regex]::Replace($Html, '<!--.*?-->', '', $options)
  $htmlWithoutScriptContent = [Regex]::Replace($htmlWithoutComments, '(<script\b[^>]*>).*?</script\s*>', '$1</script>', $options)
  return [Regex]::Replace($htmlWithoutScriptContent, '(<style\b[^>]*>).*?</style\s*>', '$1</style>', $options)
}

function Test-HtmlAttributeReference {
  param (
    [string]$Html,
    [string]$TagName,
    [string]$AttributeName,
    [string]$AttributeValue
  )

  $escapedTagName = [Regex]::Escape($TagName)
  $escapedAttributeName = [Regex]::Escape($AttributeName)
  $escapedAttributeValue = [Regex]::Escape($AttributeValue)
  $doubleQuote = [char]34
  $singleQuote = [char]39
  $attributeValuePattern = "${doubleQuote}${escapedAttributeValue}${doubleQuote}|${singleQuote}${escapedAttributeValue}${singleQuote}|${escapedAttributeValue}(?=[\s>/])"
  $pattern = "<\s*$escapedTagName\b(?=[^>]*\s$escapedAttributeName\s*=\s*(?:$attributeValuePattern))[^>]*>"

  return [Regex]::IsMatch($Html, $pattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
}

foreach ($file in $requiredFiles) {
  $path = Join-Path $root $file
  if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
    $failures.Add("Missing required file: $file")
  }
}

foreach ($page in $pages) {
  $path = Join-Path $root $page
  if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
    continue
  }

  $html = Get-Content -LiteralPath $path -Raw -Encoding UTF8
  $referenceHtml = Get-HtmlForReferenceChecks -Html $html

  if (-not (Test-HtmlAttributeReference -Html $referenceHtml -TagName "link" -AttributeName "href" -AttributeValue "assets/styles.css")) {
    $failures.Add("$page does not reference assets/styles.css")
  }

  if (-not (Test-HtmlAttributeReference -Html $referenceHtml -TagName "script" -AttributeName "src" -AttributeValue "assets/app.js")) {
    $failures.Add("$page does not reference assets/app.js")
  }

  foreach ($target in $pages) {
    if (-not (Test-HtmlAttributeReference -Html $referenceHtml -TagName "a" -AttributeName "href" -AttributeValue $target)) {
      $failures.Add("$page does not link to $target")
    }
  }
}

foreach ($pageDefinition in $pageDefinitions) {
  $path = Join-Path $root $pageDefinition.File
  if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
    continue
  }

  $html = Get-Content -LiteralPath $path -Raw -Encoding UTF8
  foreach ($marker in $pageDefinition.Markers) {
    if (-not $html.Contains($marker)) {
      $failures.Add("$($pageDefinition.File) missing content marker: $marker")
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
