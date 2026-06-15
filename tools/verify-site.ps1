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

  $htmlWithoutBlockContent = Remove-HtmlScriptAndStyleBodies -Html $Html
  return Remove-HtmlComments -Html $htmlWithoutBlockContent
}

function Test-HtmlNameCharacter {
  param (
    [char]$Character
  )

  return [char]::IsLetterOrDigit($Character) -or $Character -eq "-" -or $Character -eq "_" -or $Character -eq ":"
}

function Get-HtmlTagEnd {
  param (
    [string]$Html,
    [int]$TagStart
  )

  $length = $Html.Length
  $position = $TagStart + 1
  $doubleQuote = [char]34
  $singleQuote = [char]39
  $quote = [char]0

  while ($position -lt $length) {
    $character = $Html[$position]
    if ($quote -ne [char]0) {
      if ($character -eq $quote) {
        $quote = [char]0
      }
    } elseif ($character -eq $doubleQuote -or $character -eq $singleQuote) {
      $quote = $character
    } elseif ($character -eq ">") {
      return $position
    }

    $position++
  }

  return -1
}

function Get-HtmlOpeningTagTokens {
  param (
    [string]$Html
  )

  $tokens = New-Object System.Collections.Generic.List[object]
  $length = $Html.Length
  $index = 0

  while ($index -lt $length) {
    $tagStart = $Html.IndexOf("<", $index, [System.StringComparison]::Ordinal)
    if ($tagStart -lt 0) {
      break
    }

    if ($tagStart + 3 -lt $length -and $Html.Substring($tagStart, 4) -eq "<!--") {
      $commentEnd = $Html.IndexOf("-->", $tagStart + 4, [System.StringComparison]::Ordinal)
      if ($commentEnd -lt 0) {
        break
      }

      $index = $commentEnd + 3
      continue
    }

    $position = $tagStart + 1
    if ($position -ge $length -or $Html[$position] -eq "/" -or $Html[$position] -eq "!" -or $Html[$position] -eq "?") {
      $tagEnd = Get-HtmlTagEnd -Html $Html -TagStart $tagStart
      if ($tagEnd -lt 0) {
        break
      }

      $index = $tagEnd + 1
      continue
    }

    $nameStart = $position
    if (-not (Test-HtmlNameCharacter -Character $Html[$position])) {
      $index = $tagStart + 1
      continue
    }

    while ($position -lt $length -and (Test-HtmlNameCharacter -Character $Html[$position])) {
      $position++
    }

    if ($position -eq $nameStart) {
      $tagEnd = Get-HtmlTagEnd -Html $Html -TagStart $tagStart
      if ($tagEnd -lt 0) {
        break
      }

      $index = $tagEnd + 1
      continue
    }

    $currentTagName = $Html.Substring($nameStart, $position - $nameStart)
    $tagEnd = Get-HtmlTagEnd -Html $Html -TagStart $tagStart
    if ($tagEnd -lt 0) {
      break
    }

    $tokens.Add([pscustomobject]@{
      Name = $currentTagName
      Start = $tagStart
      End = $tagEnd
      Text = $Html.Substring($tagStart, $tagEnd - $tagStart + 1)
    })

    $index = $tagEnd + 1
  }

  return $tokens
}

function Get-HtmlOpeningTags {
  param (
    [string]$Html,
    [string]$TagName
  )

  $tags = New-Object System.Collections.Generic.List[string]
  foreach ($token in (Get-HtmlOpeningTagTokens -Html $Html)) {
    if ([string]::Equals($token.Name, $TagName, [System.StringComparison]::OrdinalIgnoreCase)) {
      $tags.Add($token.Text)
    }
  }

  return $tags
}

function Remove-HtmlComments {
  param (
    [string]$Html
  )

  $builder = New-Object System.Text.StringBuilder
  $copyStart = 0
  $length = $Html.Length
  $index = 0

  while ($index -lt $length) {
    $tagStart = $Html.IndexOf("<", $index, [System.StringComparison]::Ordinal)
    if ($tagStart -lt 0) {
      break
    }

    if ($tagStart + 3 -lt $length -and $Html.Substring($tagStart, 4) -eq "<!--") {
      $commentEnd = $Html.IndexOf("-->", $tagStart + 4, [System.StringComparison]::Ordinal)
      [void]$builder.Append($Html.Substring($copyStart, $tagStart - $copyStart))
      if ($commentEnd -lt 0) {
        $copyStart = $length
        break
      }

      $copyStart = $commentEnd + 3
      $index = $copyStart
      continue
    }

    $tagEnd = Get-HtmlTagEnd -Html $Html -TagStart $tagStart
    if ($tagEnd -lt 0) {
      break
    }

    $index = $tagEnd + 1
  }

  [void]$builder.Append($Html.Substring($copyStart))
  return $builder.ToString()
}

function Remove-HtmlScriptAndStyleBodies {
  param (
    [string]$Html
  )

  $builder = New-Object System.Text.StringBuilder
  $copyStart = 0
  $options = [System.Text.RegularExpressions.RegexOptions]::IgnoreCase
  $closingRegexes = @{
    "script" = [regex]::new("</script\s*>", $options)
    "style" = [regex]::new("</style\s*>", $options)
  }

  foreach ($token in (Get-HtmlOpeningTagTokens -Html $Html)) {
    if ($token.Start -lt $copyStart) {
      continue
    }

    if (-not [string]::Equals($token.Name, "script", [System.StringComparison]::OrdinalIgnoreCase) -and
        -not [string]::Equals($token.Name, "style", [System.StringComparison]::OrdinalIgnoreCase)) {
      continue
    }

    $closingRegex = $closingRegexes[$token.Name.ToLowerInvariant()]
    $closingMatch = $closingRegex.Match($Html, $token.End + 1)
    if (-not $closingMatch.Success) {
      [void]$builder.Append($Html.Substring($copyStart, $token.End + 1 - $copyStart))
      $copyStart = $Html.Length
      break
    }

    if ($closingMatch.Index -lt $token.End + 1) {
      continue
    }

    [void]$builder.Append($Html.Substring($copyStart, $token.End + 1 - $copyStart))
    $copyStart = $closingMatch.Index
  }

  [void]$builder.Append($Html.Substring($copyStart))
  return $builder.ToString()
}

function Get-HtmlAttributes {
  param (
    [string]$Tag
  )

  $attributes = New-Object 'System.Collections.Generic.Dictionary[string,string]' -ArgumentList ([System.StringComparer]::OrdinalIgnoreCase)
  $length = $Tag.Length
  $index = $Tag.IndexOf("<", [System.StringComparison]::Ordinal)
  if ($index -lt 0) {
    return $attributes
  }

  $index++
  if ($index -ge $length -or -not (Test-HtmlNameCharacter -Character $Tag[$index])) {
    return $attributes
  }

  while ($index -lt $length -and (Test-HtmlNameCharacter -Character $Tag[$index])) {
    $index++
  }

  while ($index -lt $length) {
    while ($index -lt $length -and ([char]::IsWhiteSpace($Tag[$index]) -or $Tag[$index] -eq "/")) {
      $index++
    }

    if ($index -ge $length -or $Tag[$index] -eq ">") {
      break
    }

    $nameStart = $index
    while ($index -lt $length -and -not [char]::IsWhiteSpace($Tag[$index]) -and $Tag[$index] -ne "=" -and $Tag[$index] -ne "/" -and $Tag[$index] -ne ">") {
      $index++
    }

    if ($index -eq $nameStart) {
      $index++
      continue
    }

    $attributeName = $Tag.Substring($nameStart, $index - $nameStart)
    while ($index -lt $length -and [char]::IsWhiteSpace($Tag[$index])) {
      $index++
    }

    $attributeValue = ""
    if ($index -lt $length -and $Tag[$index] -eq "=") {
      $index++
      while ($index -lt $length -and [char]::IsWhiteSpace($Tag[$index])) {
        $index++
      }

      if ($index -lt $length -and ($Tag[$index] -eq [char]34 -or $Tag[$index] -eq [char]39)) {
        $quote = $Tag[$index]
        $index++
        $valueStart = $index
        while ($index -lt $length -and $Tag[$index] -ne $quote) {
          $index++
        }

        $attributeValue = $Tag.Substring($valueStart, $index - $valueStart)
        if ($index -lt $length) {
          $index++
        }
      } else {
        $valueStart = $index
        while ($index -lt $length -and -not [char]::IsWhiteSpace($Tag[$index]) -and $Tag[$index] -ne "/" -and $Tag[$index] -ne ">") {
          $index++
        }

        $attributeValue = $Tag.Substring($valueStart, $index - $valueStart)
      }
    }

    if (-not $attributes.ContainsKey($attributeName)) {
      $attributes.Add($attributeName, $attributeValue)
    }
  }

  return $attributes
}

function Test-HtmlAttributeReference {
  param (
    [string]$Html,
    [string]$TagName,
    [string]$AttributeName,
    [string]$AttributeValue
  )

  foreach ($tag in (Get-HtmlOpeningTags -Html $Html -TagName $TagName)) {
    $attributes = Get-HtmlAttributes -Tag $tag
    if ($attributes.ContainsKey($AttributeName) -and [string]::Equals($attributes[$AttributeName], $AttributeValue, [System.StringComparison]::Ordinal)) {
      return $true
    }
  }

  return $false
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

  foreach ($imageTag in (Get-HtmlOpeningTags -Html $referenceHtml -TagName "img")) {
    $attributes = Get-HtmlAttributes -Tag $imageTag

    if (-not $attributes.ContainsKey("src") -or [string]::IsNullOrWhiteSpace($attributes["src"])) {
      $failures.Add("$page image missing src")
      continue
    }

    if (-not $attributes.ContainsKey("alt") -or [string]::IsNullOrWhiteSpace($attributes["alt"])) {
      $failures.Add("$page image missing alt text")
    }

    $imageSource = $attributes["src"]
    if ($imageSource -match "^(https?:)?//" -or $imageSource -match "^data:") {
      $failures.Add("$page image uses external source: $imageSource")
      continue
    }

    $normalizedImageSource = $imageSource -replace "/", [System.IO.Path]::DirectorySeparatorChar
    $imagePath = Join-Path $root $normalizedImageSource
    if (-not (Test-Path -LiteralPath $imagePath -PathType Leaf)) {
      $failures.Add("$page image source does not exist: $imageSource")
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
