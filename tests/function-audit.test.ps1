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

$textCompare = Get-Content -Raw -LiteralPath (Join-Path $root 'MainFunction/其他工具/文本比较工具2.html')
Assert-True ($textCompare -match 'id=["'']legendDiffLeft["'']') '文本比较工具 2 缺少左侧差异字符图例节点'
Assert-True ($textCompare -match 'id=["'']legendDiffRight["'']') '文本比较工具 2 缺少右侧差异字符图例节点'

$jsonTool = Get-Content -Raw -LiteralPath (Join-Path $root 'MainFunction/文件处理/JSON工具.html')
Assert-True ($jsonTool -match '<label[^>]*for=["'']batch-files["'']') 'JSON 工具批量文件拖拽区域缺少 for="batch-files"'

$jsonLintPluginIndex = $jsonTool.IndexOf('addon/lint/json-lint.min.js')
$jsonLintLibraryIndex = $jsonTool.IndexOf('jsonlint/1.6.0/jsonlint.min.js')
Assert-True ($jsonLintLibraryIndex -ge 0 -and $jsonLintPluginIndex -ge 0 -and $jsonLintLibraryIndex -lt $jsonLintPluginIndex) 'JSON 工具必须先加载 jsonlint，再加载 CodeMirror JSON lint 插件'

Write-Output 'PASS: function audit regression contract'
