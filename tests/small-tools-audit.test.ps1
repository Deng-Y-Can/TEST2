$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot

function Assert-True {
    param(
        [bool]$Condition,
        [string]$Message
    )

    if (-not $Condition) {
        throw "FAIL: $Message"
    }
}

$tailwindFallbackPages = @(
    'MainFunction/common/template.html',
    'MainFunction/图片工具/二维码生成器.html',
    'MainFunction/开发工具/CSharp代码编辑器.html',
    'MainFunction/开发工具/JavaScript工具.html',
    'MainFunction/开发工具/Python工具.html',
    'MainFunction/文件处理/PDF工具.html',
    'MainFunction/其他工具/网页工具.html',
    'MainFunction/开发工具/算法可视化/index.html'
)

foreach ($relativePath in $tailwindFallbackPages) {
    $pagePath = Join-Path $root $relativePath
    $content = Get-Content -Raw -LiteralPath $pagePath
    Assert-True (-not ($content -match 'unpkg\.com/tailwindcss@3\.4\.14')) "仍存在无效 Tailwind fallback: $relativePath"
    Assert-True (-not ($content -match 'window\.TailwindCSS\s*\|\|\s*document\.write')) "仍存在动态 Tailwind fallback: $relativePath"
}

$textComparePath = Join-Path $root 'MainFunction/其他工具/文本比较工具2.html'
$textCompare = Get-Content -Raw -LiteralPath $textComparePath
Assert-True ($textCompare -match 'id=["'']legendDiffLeft["'']') '文本比较工具 2 缺少左侧差异字符图例节点'
Assert-True ($textCompare -match 'id=["'']legendDiffRight["'']') '文本比较工具 2 缺少右侧差异字符图例节点'

Write-Output 'PASS: small tools audit contract'
