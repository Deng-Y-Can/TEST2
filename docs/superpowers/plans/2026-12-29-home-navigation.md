# 主界面导航与工具目录重构 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 将 Candy 工具箱首页改造成按用途组织、可搜索和可筛选的主目录，并移除旧版导航页面。

**Architecture:** 继续使用静态 `index.html`，把主目录维护为首页脚本中的结构化工具数据，由统一渲染函数生成精选区、分类导航和全部工具卡片。首页使用自包含 CSS 和共享样式，交互全部使用原生 JavaScript，不引入框架或构建步骤。

**Tech Stack:** HTML5、CSS3、Tailwind CSS CDN、Font Awesome、原生 JavaScript、PowerShell 静态检查。

**Spec:** `docs/superpowers/specs/2026-12-29-home-navigation-design.md`

## Global Constraints

- 主入口保持为 `index.html`。
- 首页只使用 `MainFunction` 作为当前主目录，旧版导航页面不再保留。
- 不重写工具页面本身，不改变 `MainFunction` 下现有工具页面的相对路径和打开方式。
- 不引入后端、账号体系、远程数据或新的构建框架。
- 首页需要在没有构建工具的情况下直接打开运行。
- 五个分组固定为：文件与数据、图片与媒体、代码与开发、效率与小工具、导航与资源。

## Review Focus

- 入口覆盖：`MainFunction` 下每个工具页面和 `books-navigation.html` 都应在首页数据中出现且链接可访问；由任务 1 的链接完整性检查覆盖。
- 同名版本：计算器、元素周期表、文本比较、颜色选择器和网页工具的多个版本必须保留独立入口；由任务 1 的数据检查覆盖。
- 搜索输入：大小写、空格和中文关键词都应能匹配名称、描述或标签；由任务 2 的交互检查覆盖。
- 空结果：搜索/筛选无结果时不能留下空白区域，应显示提示和清除操作；由任务 2 的交互检查覆盖。
- 移动端：菜单打开、选择分类后自动收起，窄屏下搜索和卡片不溢出；由任务 2 的响应式检查覆盖。

### Task 1: 重建首页信息架构与工具目录

**Files:**
- Modify: `index.html`

**Interfaces:**
- Produces: `toolCatalog` 数组，每项包含 `id`、`name`、`description`、`category`、`tags`、`href`、`icon`、`tone`、`featured` 字段；后续渲染和筛选逻辑只消费这组数据。
- Produces: 五个带稳定 `id` 的分类区块、分类导航按钮、搜索输入框和工具列表容器。

- [x] **Step 1: 建立首页目录数据并核对入口覆盖**

  在 `index.html` 的脚本区域定义 `toolCatalog`，完整录入 `MainFunction` 现有 41 个工具入口和 `books-navigation.html`，按设计文档中的五类分组。对多版本入口保留独立数据项，名称中明确标注版本或用途；为约 8 个常用入口设置 `featured: true`。

- [x] **Step 2: 替换首页结构**

  保留项目品牌和特色说明，但重做顶部导航、首屏、精选工具和全部工具区域：顶部显示五类分类入口；首屏包含产品定位、工具数量、搜索输入和“浏览全部”操作；工具区域提供分类筛选、结果计数、精选网格、全部工具容器和无结果状态；页脚移除旧版导航链接。

- [x] **Step 3: 用统一模板渲染精选区和全部工具区**

  添加 `renderToolCard(tool, compact)`、`renderFeaturedTools()` 和 `renderAllTools()`，从 `toolCatalog` 生成链接卡片，统一输出图标、名称、描述、标签和分类信息，避免手工维护两套卡片 HTML。渲染结果必须继续使用当前 `MainFunction/...` 相对路径。

- [x] **Step 4: 检查目录数据完整性**

  用 PowerShell 从 `toolCatalog` 和文件系统分别提取 `.html`/`index.html` 目标，确认每个主目录工具至少有一个入口、所有 `href` 目标存在，并确认首页不再包含 `Page/旧版工具导航.html` 引用。

### Task 2: 实现首页导航、搜索筛选和视觉响应

**Files:**
- Modify: `index.html`
- Modify: `MainFunction/common/styles.css`（仅在首页需要的共享交互样式无法内联复用时修改）

**Interfaces:**
- Consumes: Task 1 的 `toolCatalog`、分类区块和工具容器。
- Produces: `normalizeSearchText(value)`、`getVisibleTools()`、`updateToolView()`、`setActiveCategory(category)`、`clearToolSearch()`；这些函数共同维护搜索、分类筛选、结果计数和导航激活状态。

- [x] **Step 1: 实现分类导航状态**

  顶部分类按钮和工具区筛选按钮共用当前分类状态；点击后更新激活样式、筛选结果和对应分组滚动位置。移动端菜单在选择后关闭，键盘 Tab/Enter 可操作。

- [x] **Step 2: 实现搜索与筛选**

  `normalizeSearchText(value)` 使用 `String(value).trim().toLocaleLowerCase()` 处理输入；`getVisibleTools()` 在工具名称、描述和标签合并文本上进行匹配，并叠加当前分类筛选；输入变化时调用 `updateToolView()`，更新卡片、结果数量和空状态。

- [x] **Step 3: 实现空状态和清除行为**

  无匹配结果时隐藏工具网格、显示提示文案和清除按钮；`clearToolSearch()` 清空搜索并恢复当前分类，清除按钮和空状态按钮均可用。

- [x] **Step 4: 重做视觉样式与响应式布局**

  在 `index.html` 的首页专用样式中降低现有卡片 hover 放大和过强发光，增加导航激活态、输入框焦点态、分类标签、精选区层级、紧凑工具卡片和移动端单列/双列布局。使用 `prefers-reduced-motion` 保持低动画模式下的可读性与可用性。

- [x] **Step 5: 做静态交互检查**

  启动本地 HTTP 服务后验证：搜索工具名/中文标签能过滤；切换五个分类只显示对应工具；清除后恢复；移动端菜单能打开/关闭；所有工具卡片可点击；页面无 JavaScript 控制台错误。

### Task 3: 移除旧版导航并完成交付验证

**Files:**
- Delete: `Page/旧版工具导航.html`
- Modify: `README.md`（仅在其仍把旧版导航描述为主入口时更新）

**Interfaces:**
- Consumes: Task 1 首页目录和 Task 2 交互实现。
- Produces: 只保留主目录首页入口的静态项目状态。

- [x] **Step 1: 删除旧版导航页面**

  删除 `Page/旧版工具导航.html`，不删除 `Page` 下其他历史工具页面，不移动 `MainFunction` 下任何文件。

- [x] **Step 2: 检查残留引用和文档一致性**

  使用 `rg` 搜索 `Page/旧版工具导航.html`、旧版导航文案和失效路径；首页、README 和设计文档中都不应再把旧版导航作为可用主入口。

- [x] **Step 3: 运行最终验证**

  使用本地 HTTP 服务打开 `index.html`，验证首屏布局、分类导航、搜索筛选、空状态、移动端菜单和工具链接；再运行 PowerShell 静态检查确认 HTML 脚本标签闭合、工具目标文件存在、删除目标不存在。记录实际验证结果后再交付。
