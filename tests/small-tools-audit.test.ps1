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

$webNavigationPath = Join-Path $root 'MainFunction/其他工具/网页工具.html'
$webNavigation = Get-Content -Raw -LiteralPath $webNavigationPath
Assert-True ($webNavigation -match 'href=["''][^"'']*common/tool-ui\.css["'']') '网页导航页缺少公共工具样式引用'
Assert-True ($webNavigation -match 'id=["'']mobile-menu-btn["''][^>]*aria-label=') '网页导航移动菜单缺少可访问名称'
Assert-True ($webNavigation -match 'id=["'']category-list["'']') '网页导航页缺少分类列表容器'
Assert-True ($webNavigation -match 'id=["'']website-container["'']') '网页导航页缺少网站卡片容器'
Assert-True ($webNavigation -match 'id=["'']favorites-modal["'']') '网页导航页缺少收藏弹窗容器'
Assert-True ($webNavigation -match 'id=["'']clear-filters["'']') '网页导航页缺少无结果清除筛选入口'
Assert-True ($webNavigation -match 'card\.className\s*=\s*`tool-card') '网页导航主列表卡片缺少公共卡片样式'

$toolUiPath = Join-Path $root 'MainFunction/common/tool-ui.css'
Assert-True (Test-Path -LiteralPath $toolUiPath) '缺少公共工具样式文件'
$toolUi = Get-Content -Raw -LiteralPath $toolUiPath
Assert-True ($toolUi -match '\.tool-page') '公共工具样式缺少页面基础样式'
Assert-True ($toolUi -match '\.tool-panel') '公共工具样式缺少面板样式'
Assert-True ($toolUi -match '\.tool-sidebar\.is-open') '公共工具样式缺少移动端分类面板状态'
Assert-True ($toolUi -match '\.tool-table-wrap') '公共工具样式缺少表格横向滚动容器'
Assert-True ($toolUi -match '\.tool-table') '公共工具样式缺少可读表格样式'
Assert-True ($toolUi -match 'min-width:\s*42rem') '公共工具表格缺少列宽下限'
Assert-True ($toolUi -match 'overflow-wrap:\s*anywhere') '公共工具表格缺少长文本换行规则'

$databasePath = Join-Path $root 'MainFunction/数据库管理/数据库管理.html'
$databasePage = Get-Content -Raw -LiteralPath $databasePath
Assert-True ($databasePage -match 'href=["''][^"'']*common/tool-ui\.css["'']') '数据库管理页缺少公共工具样式引用'
Assert-True ($databasePage -match 'tool-db-shell') '数据库管理页缺少专用工作区样式标记'
Assert-True ($databasePage -match 'id=["'']databaseList["'']') '数据库管理页缺少数据库列表容器'
Assert-True ($databasePage -match 'id=["'']welcomeScreen["'']') '数据库管理页缺少欢迎空状态'
Assert-True ($databasePage -match 'id=["'']tableContent["'']') '数据库管理页缺少表内容工作区'
Assert-True ($databasePage -match 'id=["'']createDbBtn["'']') '数据库管理页缺少创建数据库入口'
Assert-True ($databasePage -match 'id=["'']welcomeCreateDbBtn["'']') '数据库管理页缺少空状态创建入口'
Assert-True ($databasePage -match 'id=["'']resetBtn["'']') '数据库管理页缺少重置入口'
Assert-True ($databasePage -match 'databases\[currentDb\]\.tables\[tableName\]\s*=\s*\{[\s\S]*?saveDatabases\(\);\s*renderDatabaseList\(\);\s*renderTableSelector\(\);') '数据库创建表后未刷新左侧数据库表数量'
Assert-True ($databasePage -match 'tool-table-wrap') '数据库管理页缺少表格滚动容器标记'
Assert-True ($databasePage -match 'tool-table') '数据库管理页缺少可读表格标记'

$formatPath = Join-Path $root 'MainFunction/文件处理/文件格式转换工具.html'
$formatPage = Get-Content -Raw -LiteralPath $formatPath
Assert-True ($formatPage -match 'tool-table-wrap') '文件格式转换页缺少表格滚动容器标记'
Assert-True ($formatPage -match 'tool-table') '文件格式转换页缺少可读表格标记'

$xmlPath = Join-Path $root 'MainFunction/文件处理/XML转JSON工具.html'
$xmlPage = Get-Content -Raw -LiteralPath $xmlPath
Assert-True ($xmlPage -match 'tool-table') 'XML转JSON页缺少预览表格可读标记'

$chartPath = Join-Path $root 'MainFunction/实用小工具/图表生成/index.html'
$chartPage = Get-Content -Raw -LiteralPath $chartPath
Assert-True ($chartPage -match 'tool-table-wrap') '图表生成页缺少表格滚动容器标记'
Assert-True ($chartPage -match 'tool-table') '图表生成页缺少可读表格标记'

$regexPath = Join-Path $root 'MainFunction/其他工具/正则表达式工具.html'
$regexPage = Get-Content -Raw -LiteralPath $regexPath
Assert-True ($regexPage -match 'tool-table') '正则表达式页缺少速查表可读标记'

foreach ($periodicPath in @(
    (Join-Path $root 'MainFunction/实用小工具/元素周期表/index.html'),
    (Join-Path $root 'MainFunction/实用小工具/元素周期表/index2.html')
)) {
    $periodicPage = Get-Content -Raw -LiteralPath $periodicPath
    Assert-True ($periodicPage -match 'tool-table--periodic') "元素周期表缺少固定网格表格标记: $periodicPath"
}

Write-Output 'PASS: small tools audit contract'
