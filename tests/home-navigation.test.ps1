$ErrorActionPreference = 'Stop'

$repo = Split-Path -Parent $PSScriptRoot
$indexPath = Join-Path $repo 'index.html'
$html = Get-Content -Raw -LiteralPath $indexPath

function Assert-Contains([string]$Text, [string]$Needle, [string]$Message) {
    if ($Text -notmatch [regex]::Escape($Needle)) {
        throw $Message
    }
}

Assert-Contains $html 'const toolCatalog' '首页必须定义统一工具目录数据'
Assert-Contains $html 'id="toolSearch"' '首页必须提供工具搜索框'
Assert-Contains $html 'id="categoryNav"' '首页必须提供分类导航'
Assert-Contains $html 'id="emptyState"' '首页必须提供搜索空状态'
Assert-Contains $html 'function updateToolView' '首页必须提供统一筛选渲染逻辑'

if ($html -match 'Page/旧版工具导航\.html') {
    throw '首页不应继续引用旧版导航页面'
}

$catalogMatches = [regex]::Matches($html, 'href:\s*[''\"]([^''\"]+)[''\"]')
if ($catalogMatches.Count -lt 42) {
    throw "主目录工具入口数量不足，当前仅检测到 $($catalogMatches.Count) 个"
}

Write-Output "PASS: homepage navigation contract ($($catalogMatches.Count) catalog links)"
