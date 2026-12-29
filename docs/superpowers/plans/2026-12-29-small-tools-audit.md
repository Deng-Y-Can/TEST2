# 小工具稳定性与界面优化实施计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 修复已确认的小工具启动错误，并定向提升文本比较、网页导航和数据库管理三个页面的可用性与视觉层级。

**Architecture:** 继续使用独立 HTML 页面和现有页内 JavaScript，不引入框架或构建流程。新增轻量公共 CSS 只承载颜色变量、焦点态、按钮、卡片和空状态基础样式；各页面保留自己的业务逻辑和数据渲染。

**Tech Stack:** HTML、CSS、原生 JavaScript、Tailwind CDN、PowerShell 回归脚本、本地静态服务器和浏览器交互验证。

**Spec:** `docs/superpowers/specs/2026-12-29-small-tools-audit-design.md`

## Global Constraints

- 不引入前端框架、构建工具或新的运行时依赖。
- 保留现有工具数据、外链地址、核心业务函数和本地直接打开 HTML 的能力。
- 中文文案、桌面端布局和窄屏布局必须同时可用。
- 每个行为修复都先添加静态回归断言，再修改页面代码。
- 允许保留不影响功能的 Tailwind 生产提示；本计划必须消除错误 fallback 引起的 `module is not defined`。

## Review Focus

- 页面初始加载：不能因缺失 DOM 节点或错误依赖中断初始化。由 Task 1、Task 2 的启动静态检查和浏览器控制台检查覆盖。
- 文本输入差异：输入两段不同文本后，左右行数/字符数和差异内容必须更新。由 Task 2 的浏览器回归覆盖。
- 网页导航筛选：搜索、分类切换、排序和无结果状态必须继续工作。由 Task 3 的浏览器回归覆盖。
- 网页导航收藏：收藏数量和收藏弹窗必须能打开、关闭并保持已有数据。由 Task 3 的浏览器回归覆盖。
- 数据库空状态和创建流程：无数据库时显示引导，创建数据库后进入数据库工作区。由 Task 4 的浏览器回归覆盖。

## Files and Responsibilities

- Create: `tests/small-tools-audit.test.ps1` — 静态检查 DOM 契约、无效 fallback 和关键样式引用。
- Create: `MainFunction/common/tool-ui.css` — 三个目标页面共用的视觉 token、焦点态、按钮和空状态基础样式。
- Modify: `MainFunction/其他工具/文本比较工具2.html` — 补齐差异图例节点并整理公共 CSS 引用。
- Modify: `MainFunction/其他工具/网页工具.html` — 移除错误 fallback，接入公共样式并优化导航、分类、网站卡片和移动端菜单。
- Modify: `MainFunction/数据库管理/数据库管理.html` — 移除错误 fallback，接入公共样式并优化空状态、侧栏、工具栏和表格容器。
- Modify: `MainFunction/common/template.html`、`MainFunction/图片工具/二维码生成器.html`、`MainFunction/开发工具/CSharp代码编辑器.html`、`MainFunction/开发工具/JavaScript工具.html`、`MainFunction/开发工具/Python工具.html`、`MainFunction/文件处理/PDF工具.html`、`MainFunction/开发工具/算法可视化/index.html` — 删除错误的 Tailwind fallback 脚本。

## Task 1: 建立审计回归检查并清理错误 Tailwind fallback

**Files:**
- Create: `tests/small-tools-audit.test.ps1`
- Modify: the nine files listed above that contain `unpkg.com/tailwindcss@3.4.14`

**Interfaces:**
- Produces: a PowerShell command that exits non-zero when the known DOM or dependency contracts regress.

- [ ] **Step 1: Write the failing test**

  Assert that the nine affected files do not contain `unpkg.com/tailwindcss@3.4.14` or the fallback `window.TailwindCSS || document.write` pattern. Leave the text-comparison legend assertions for Task 2.

- [ ] **Step 2: Run the audit test to verify it fails**

  Run: `pwsh -NoProfile -File tests/small-tools-audit.test.ps1`

  Expected: FAIL because the current main branch still has the fallback scripts.

- [ ] **Step 3: Implement the minimal cleanup**

  Remove only the fallback script lines; keep each page's primary `cdn.tailwindcss.com/3.4.14` script unchanged.

- [ ] **Step 4: Run the audit test to verify it passes**

  Run: `pwsh -NoProfile -File tests/small-tools-audit.test.ps1`

  Expected: `PASS: Tailwind fallback audit contract`.

- [ ] **Step 5: Commit**

  Commit message: `修复小工具启动依赖与 DOM 契约`

## Task 2: 恢复文本比较工具 2 的初始化与差异交互

**Files:**
- Modify: `MainFunction/其他工具/文本比较工具2.html`
- Test: `tests/small-tools-audit.test.ps1`

**Interfaces:**
- Consumes: existing `updateColorLegends()`, `compareTexts()` and the two textareas.
- Produces: initialized legend colors and working text comparison without startup errors.

- [ ] **Step 1: Extend the failing test**

  Assert that both legend IDs are present in markup and that `updateColorLegends()` references only those existing IDs.

- [ ] **Step 2: Run the focused test**

  Run: `pwsh -NoProfile -File tests/small-tools-audit.test.ps1`

  Expected: FAIL before the IDs are added.

- [ ] **Step 3: Add the two stable legend IDs**

  Keep the existing classes and text; only add `id="legendDiffLeft"` and `id="legendDiffRight"` to the two character-difference legend spans.

- [ ] **Step 4: Verify browser behavior**

  Load the page in the local browser, fill the two textareas with `alpha\nbeta` and `alpha\ngamma`, and confirm both line counts become `2`, character counts update, and the console has no page error.

- [ ] **Step 5: Commit**

  Commit message: `修复文本比较工具初始化`

## Task 3: 优化网页导航页

**Files:**
- Create: `MainFunction/common/tool-ui.css` if not already created in Task 1.
- Modify: `MainFunction/其他工具/网页工具.html`
- Test: `tests/small-tools-audit.test.ps1`

**Interfaces:**
- Consumes: existing `search-input`, `mobile-search-input`, `category-list`, `sort-select`, `website-container`, `favorites-modal` and their current event handlers.
- Produces: the same 207-site data and filtering/favorites behavior with a clearer responsive shell.

- [ ] **Step 1: Write the visual contract assertions**

  Assert that the page references `tool-ui.css`, has an accessible mobile-menu button, retains `category-list`, `website-container`, `favorites-modal`, and has a visible empty-state action with `clear-filters`.

- [ ] **Step 2: Run the contract test to verify it fails**

  Run: `pwsh -NoProfile -File tests/small-tools-audit.test.ps1`

  Expected: FAIL because the shared stylesheet reference and accessible visual contract are not yet present.

- [ ] **Step 3: Add the shared visual foundation**

  Create `tool-ui.css` with neutral surface/ink/muted/brand variables, focus-visible ring, `.tool-shell`, `.tool-panel`, `.tool-button`, `.tool-button-secondary`, `.tool-empty-state`, and a mobile breakpoint for sidebar/menu visibility. Do not recreate Tailwind utilities.

- [ ] **Step 4: Apply the layout changes**

  Add the shared stylesheet and semantic classes to the page header, search controls, sidebar panel, website container, cards and empty state. Keep all current IDs and existing rendering/event functions. Add `aria-label`/`aria-expanded` to the mobile menu button and update the existing toggle handler to reflect the state.

- [ ] **Step 5: Verify page interactions**

  In the browser, verify: initial 207-site count; search narrows results; category click updates the title; sort changes order; favorite count and modal open/close work; clearing a no-result search restores results; narrow viewport exposes an operable mobile menu.

- [ ] **Step 6: Commit**

  Commit message: `优化网页导航工具界面`

## Task 4: 优化数据库管理页

**Files:**
- Modify: `MainFunction/数据库管理/数据库管理.html`
- Test: `tests/small-tools-audit.test.ps1`

**Interfaces:**
- Consumes: existing `databaseList`, `welcomeScreen`, `tableContent`, `dbToolbar`, `createDbBtn`, `welcomeCreateDbBtn`, `resetBtn` and database state functions.
- Produces: unchanged local database behavior with a clearer empty state and responsive workspace.

- [ ] **Step 1: Extend the visual contract test**

  Assert that the page references `tool-ui.css`, retains the empty-state IDs and action IDs, and includes a dedicated database workspace class/marker.

- [ ] **Step 2: Run the focused test to verify it fails**

  Run: `pwsh -NoProfile -File tests/small-tools-audit.test.ps1`

  Expected: FAIL before the shared visual contract is added.

- [ ] **Step 3: Apply the visual hierarchy**

  Add the shared stylesheet and classes to the sidebar shell, selected database/table rows, primary/secondary/danger buttons, `welcomeScreen`, `dbToolbar`, tab bar, table container and reset action. Make the main content horizontally scrollable for narrow tables without changing database state logic.

- [ ] **Step 4: Verify database behavior**

  In the browser, confirm the empty state is visible on first load, both create-database entry points open the existing creation flow, the new database shows the workspace, and reset returns to the empty state.

- [ ] **Step 5: Commit**

  Commit message: `优化数据库管理工具界面`

## Task 5: Full verification

**Files:**
- Modify: none unless a verification regression is found.

- [ ] **Step 1: Run static checks**

  Run: `pwsh -NoProfile -File tests/small-tools-audit.test.ps1` and `git diff --check`.

- [ ] **Step 2: Check all local tool entry points**

  Request each `MainFunction/**/*.html` page through `http://127.0.0.1:4173/` and expect HTTP 200 with no missing local entry points.

- [ ] **Step 3: Re-run browser smoke checks**

  Verify the four review-focus flows from the plan and capture any remaining non-blocking warnings separately from page errors.

- [ ] **Step 4: Report completion with file links and remaining warnings**

  Do not claim all tool pages are visually unified; report the exact pages changed and any deferred common warnings.
