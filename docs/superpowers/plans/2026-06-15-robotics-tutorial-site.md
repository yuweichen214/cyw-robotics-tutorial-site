# Robotics Tutorial Site Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a zero-beginner robotics hardware development tutorial website as a five-page static site.

**Architecture:** The site uses standalone HTML pages with shared CSS and shared JavaScript. Content is authored directly in the HTML files so the first version can open locally without Node, build tools, or a server.

**Tech Stack:** HTML5, CSS3, vanilla JavaScript, PowerShell verification scripts, Git.

---

## File Structure

- `index.html`: Home page with hero, learning console, route preview, featured lessons, and featured projects.
- `learning-path.html`: Step-by-step learning path for beginner robotics development.
- `courses.html`: Grouped course catalog for concepts, programming, hardware, control, and debugging.
- `projects.html`: Beginner project catalog with goals, difficulty, time, knowledge points, and optional hardware extensions.
- `resources.html`: Glossary, tool suggestions, hardware overview, simulation directions, and next-step learning route.
- `assets/styles.css`: Shared visual system, layout, responsive behavior, page components, and future-tech theme.
- `assets/app.js`: Shared progressive enhancement for active navigation, mobile menu, course filtering, project detail toggles, and back-to-top behavior.
- `tools/verify-site.ps1`: Static verification script that checks required files, local links, asset references, and key content markers.

---

### Task 1: Static Verification Harness

**Files:**
- Create: `tools/verify-site.ps1`

- [ ] **Step 1: Write the failing verification script**

Create `tools/verify-site.ps1` with this content:

```powershell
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
```

- [ ] **Step 2: Run verification to confirm it fails before implementation**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-site.ps1
```

Expected: FAIL with missing file messages for `index.html`, `learning-path.html`, `courses.html`, `projects.html`, `resources.html`, `assets/styles.css`, and `assets/app.js`.

- [ ] **Step 3: Commit the verification harness**

Run:

```powershell
git add tools/verify-site.ps1
git commit -m "test: add static site verification"
```

Expected: commit succeeds.

---

### Task 2: Shared Assets

**Files:**
- Create: `assets/styles.css`
- Create: `assets/app.js`

- [ ] **Step 1: Create shared CSS**

Create `assets/styles.css` with this content:

```css
:root {
  color-scheme: dark;
  --bg: #071018;
  --panel: #0d1b24;
  --panel-strong: #102532;
  --text: #eef8ff;
  --muted: #9ab0bd;
  --line: rgba(132, 218, 255, 0.2);
  --cyan: #4dd9ff;
  --green: #76f0a2;
  --amber: #ffd166;
  --danger: #ff6b6b;
  --shadow: 0 20px 50px rgba(0, 0, 0, 0.32);
}

* {
  box-sizing: border-box;
}

html {
  scroll-behavior: smooth;
}

body {
  margin: 0;
  min-height: 100vh;
  background:
    linear-gradient(180deg, rgba(7, 16, 24, 0.92), rgba(7, 16, 24, 1)),
    radial-gradient(circle at 20% 10%, rgba(77, 217, 255, 0.16), transparent 32%),
    radial-gradient(circle at 84% 18%, rgba(118, 240, 162, 0.12), transparent 28%),
    #071018;
  color: var(--text);
  font-family: "Segoe UI", "Microsoft YaHei", Arial, sans-serif;
  line-height: 1.6;
}

a {
  color: inherit;
  text-decoration: none;
}

img,
svg {
  max-width: 100%;
}

.site-header {
  position: sticky;
  top: 0;
  z-index: 20;
  border-bottom: 1px solid var(--line);
  background: rgba(7, 16, 24, 0.9);
  backdrop-filter: blur(16px);
}

.nav {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 24px;
  width: min(1180px, calc(100% - 32px));
  margin: 0 auto;
  padding: 16px 0;
}

.brand {
  display: flex;
  align-items: center;
  gap: 10px;
  font-weight: 800;
  letter-spacing: 0;
}

.brand-mark {
  display: grid;
  width: 34px;
  height: 34px;
  place-items: center;
  border: 1px solid rgba(77, 217, 255, 0.55);
  border-radius: 8px;
  background: linear-gradient(135deg, rgba(77, 217, 255, 0.2), rgba(118, 240, 162, 0.14));
  color: var(--cyan);
}

.nav-toggle {
  display: none;
  border: 1px solid var(--line);
  border-radius: 8px;
  background: var(--panel);
  color: var(--text);
  padding: 8px 10px;
}

.nav-links {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: flex-end;
  gap: 8px;
}

.nav-links a {
  border: 1px solid transparent;
  border-radius: 8px;
  color: var(--muted);
  padding: 8px 12px;
  font-size: 0.95rem;
}

.nav-links a:hover,
.nav-links a.active {
  border-color: rgba(77, 217, 255, 0.42);
  background: rgba(77, 217, 255, 0.08);
  color: var(--text);
}

.section {
  width: min(1180px, calc(100% - 32px));
  margin: 0 auto;
  padding: 64px 0;
}

.hero {
  display: grid;
  grid-template-columns: minmax(0, 1.1fr) minmax(320px, 0.9fr);
  gap: 40px;
  align-items: center;
  min-height: calc(100vh - 78px);
  padding-top: 42px;
  padding-bottom: 42px;
}

.eyebrow {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  color: var(--green);
  font-size: 0.92rem;
  font-weight: 700;
}

.hero h1,
.page-hero h1 {
  margin: 16px 0;
  max-width: 820px;
  font-size: clamp(2.4rem, 6vw, 5.7rem);
  line-height: 1.02;
  letter-spacing: 0;
}

.page-hero h1 {
  font-size: clamp(2.2rem, 4.5vw, 4.6rem);
}

.lead {
  max-width: 740px;
  color: #c7d8e3;
  font-size: clamp(1rem, 2vw, 1.25rem);
}

.actions {
  display: flex;
  flex-wrap: wrap;
  gap: 12px;
  margin-top: 28px;
}

.button {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  min-height: 44px;
  border: 1px solid rgba(77, 217, 255, 0.52);
  border-radius: 8px;
  background: rgba(77, 217, 255, 0.12);
  color: var(--text);
  padding: 10px 16px;
  font-weight: 700;
}

.button.primary {
  border-color: rgba(118, 240, 162, 0.72);
  background: linear-gradient(135deg, rgba(77, 217, 255, 0.22), rgba(118, 240, 162, 0.18));
}

.button:hover {
  transform: translateY(-1px);
}

.console {
  border: 1px solid var(--line);
  border-radius: 8px;
  background: linear-gradient(180deg, rgba(16, 37, 50, 0.92), rgba(13, 27, 36, 0.94));
  box-shadow: var(--shadow);
  overflow: hidden;
}

.console-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  border-bottom: 1px solid var(--line);
  padding: 14px 16px;
  color: var(--muted);
  font-size: 0.88rem;
}

.status-dot {
  display: inline-block;
  width: 9px;
  height: 9px;
  border-radius: 50%;
  background: var(--green);
  box-shadow: 0 0 20px rgba(118, 240, 162, 0.78);
}

.console-body {
  padding: 18px;
}

.signal-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 12px;
}

.metric,
.card,
.path-step,
.resource-item,
.project-card,
.course-card {
  border: 1px solid var(--line);
  border-radius: 8px;
  background: rgba(13, 27, 36, 0.78);
}

.metric {
  min-height: 104px;
  padding: 14px;
}

.metric strong {
  display: block;
  margin-top: 8px;
  font-size: 1.5rem;
}

.metric span,
.meta,
.card p,
.path-step p,
.resource-item p,
.project-card p,
.course-card p {
  color: var(--muted);
}

.section-heading {
  display: flex;
  align-items: end;
  justify-content: space-between;
  gap: 24px;
  margin-bottom: 24px;
}

.section-heading h2 {
  margin: 0;
  font-size: clamp(1.8rem, 3vw, 2.8rem);
  letter-spacing: 0;
}

.grid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 18px;
}

.grid.two {
  grid-template-columns: repeat(2, minmax(0, 1fr));
}

.card,
.course-card,
.project-card,
.resource-item {
  padding: 20px;
}

.card h3,
.course-card h3,
.project-card h3,
.resource-item h3,
.path-step h3 {
  margin-top: 0;
}

.tag-list {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-top: 14px;
}

.tag {
  border: 1px solid rgba(77, 217, 255, 0.28);
  border-radius: 999px;
  color: #c9f3ff;
  padding: 4px 9px;
  font-size: 0.82rem;
}

.page-hero {
  border-bottom: 1px solid var(--line);
  background:
    linear-gradient(90deg, rgba(77, 217, 255, 0.1), transparent),
    rgba(7, 16, 24, 0.62);
}

.path {
  display: grid;
  gap: 16px;
}

.path-step {
  display: grid;
  grid-template-columns: 76px minmax(0, 1fr);
  gap: 18px;
  padding: 20px;
}

.step-index {
  display: grid;
  width: 54px;
  height: 54px;
  place-items: center;
  border: 1px solid rgba(118, 240, 162, 0.52);
  border-radius: 8px;
  color: var(--green);
  font-weight: 800;
}

.filters {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
  margin-bottom: 22px;
}

.filter-button {
  border: 1px solid var(--line);
  border-radius: 999px;
  background: rgba(13, 27, 36, 0.9);
  color: var(--muted);
  cursor: pointer;
  padding: 8px 13px;
}

.filter-button.active,
.filter-button:hover {
  border-color: rgba(118, 240, 162, 0.56);
  color: var(--text);
}

.project-toggle {
  margin-top: 14px;
  border: 1px solid var(--line);
  border-radius: 8px;
  background: rgba(77, 217, 255, 0.08);
  color: var(--text);
  cursor: pointer;
  padding: 8px 12px;
}

.project-details {
  display: none;
  margin-top: 14px;
  color: var(--muted);
}

.project-card.expanded .project-details {
  display: block;
}

.footer {
  border-top: 1px solid var(--line);
  color: var(--muted);
  padding: 28px 0;
  text-align: center;
}

.back-to-top {
  position: fixed;
  right: 18px;
  bottom: 18px;
  display: none;
  border: 1px solid rgba(77, 217, 255, 0.5);
  border-radius: 8px;
  background: var(--panel-strong);
  color: var(--text);
  cursor: pointer;
  padding: 10px 12px;
}

.back-to-top.visible {
  display: inline-flex;
}

@media (max-width: 860px) {
  .nav {
    align-items: flex-start;
  }

  .nav-toggle {
    display: inline-flex;
  }

  .nav-links {
    display: none;
    width: 100%;
    justify-content: flex-start;
  }

  .nav-links.open {
    display: flex;
  }

  .nav {
    flex-wrap: wrap;
  }

  .hero {
    grid-template-columns: 1fr;
    min-height: auto;
  }

  .grid,
  .grid.two {
    grid-template-columns: 1fr;
  }

  .section-heading {
    display: block;
  }
}

@media (max-width: 560px) {
  .section {
    width: min(100% - 24px, 1180px);
    padding: 44px 0;
  }

  .hero h1,
  .page-hero h1 {
    font-size: 2.25rem;
  }

  .signal-grid {
    grid-template-columns: 1fr;
  }

  .path-step {
    grid-template-columns: 1fr;
  }
}
```

- [ ] **Step 2: Create shared JavaScript**

Create `assets/app.js` with this content:

```javascript
(() => {
  const currentPage = window.location.pathname.split("/").pop() || "index.html";

  document.querySelectorAll("[data-nav]").forEach((link) => {
    const href = link.getAttribute("href");
    if (href === currentPage) {
      link.classList.add("active");
      link.setAttribute("aria-current", "page");
    }
  });

  const toggle = document.querySelector("[data-nav-toggle]");
  const links = document.querySelector("[data-nav-links]");
  if (toggle && links) {
    toggle.addEventListener("click", () => {
      const isOpen = links.classList.toggle("open");
      toggle.setAttribute("aria-expanded", String(isOpen));
    });
  }

  const filterButtons = document.querySelectorAll("[data-filter]");
  const courseCards = document.querySelectorAll("[data-course-group]");
  filterButtons.forEach((button) => {
    button.addEventListener("click", () => {
      const filter = button.dataset.filter;
      filterButtons.forEach((item) => item.classList.remove("active"));
      button.classList.add("active");

      courseCards.forEach((card) => {
        const shouldShow = filter === "all" || card.dataset.courseGroup === filter;
        card.hidden = !shouldShow;
      });
    });
  });

  document.querySelectorAll("[data-project-toggle]").forEach((button) => {
    button.addEventListener("click", () => {
      const card = button.closest(".project-card");
      if (!card) return;

      const expanded = card.classList.toggle("expanded");
      button.setAttribute("aria-expanded", String(expanded));
      button.textContent = expanded ? "收起步骤" : "查看步骤";
    });
  });

  const backToTop = document.querySelector("[data-back-to-top]");
  if (backToTop) {
    window.addEventListener("scroll", () => {
      backToTop.classList.toggle("visible", window.scrollY > 420);
    });

    backToTop.addEventListener("click", () => {
      window.scrollTo({ top: 0, behavior: "smooth" });
    });
  }
})();
```

- [ ] **Step 3: Run verification to confirm assets alone are not enough**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-site.ps1
```

Expected: FAIL with missing HTML page messages, and no missing messages for `assets/styles.css` or `assets/app.js`.

- [ ] **Step 4: Commit shared assets**

Run:

```powershell
git add assets/styles.css assets/app.js
git commit -m "feat: add shared site assets"
```

Expected: commit succeeds.

---

### Task 3: Home Page

**Files:**
- Create: `index.html`

- [ ] **Step 1: Create home page**

Create `index.html` with this content:

```html
<!doctype html>
<html lang="zh-CN">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>机器人硬件开发教程 | RoboForge Lab</title>
    <meta name="description" content="面向零基础学习者的机器人硬件开发教程网站，从通用原理、编程基础、传感器、执行器到项目实战。">
    <link rel="stylesheet" href="assets/styles.css">
  </head>
  <body>
    <header class="site-header">
      <nav class="nav" aria-label="主导航">
        <a class="brand" href="index.html">
          <span class="brand-mark">RF</span>
          <span>RoboForge Lab</span>
        </a>
        <button class="nav-toggle" type="button" data-nav-toggle aria-expanded="false">菜单</button>
        <div class="nav-links" data-nav-links>
          <a data-nav href="index.html">首页</a>
          <a data-nav href="learning-path.html">学习路径</a>
          <a data-nav href="courses.html">课程</a>
          <a data-nav href="projects.html">项目</a>
          <a data-nav href="resources.html">资源</a>
        </div>
      </nav>
    </header>

    <main>
      <section class="section hero">
        <div>
          <span class="eyebrow">零基础机器人硬件开发</span>
          <h1>从第一行控制逻辑开始，理解机器人如何感知、判断和行动。</h1>
          <p class="lead">这里不先绑定具体开发板。你会先掌握机器人系统的通用思路，再把编程、传感器、执行器和调试方法连成完整项目。</p>
          <div class="actions">
            <a class="button primary" href="learning-path.html">查看学习路径</a>
            <a class="button" href="projects.html">浏览项目实战</a>
          </div>
        </div>
        <aside class="console" aria-label="机器人学习控制台">
          <div class="console-header">
            <span><span class="status-dot"></span> 学习控制台在线</span>
            <span>BEGINNER MODE</span>
          </div>
          <div class="console-body">
            <div class="signal-grid">
              <div class="metric"><span>路径阶段</span><strong>6</strong><span>从认知到综合项目</span></div>
              <div class="metric"><span>核心模块</span><strong>5</strong><span>编程、硬件、传感、运动、调试</span></div>
              <div class="metric"><span>入门项目</span><strong>4</strong><span>模拟练习优先</span></div>
              <div class="metric"><span>硬件绑定</span><strong>0</strong><span>先学通用原理</span></div>
            </div>
          </div>
        </aside>
      </section>

      <section class="section">
        <div class="section-heading">
          <div>
            <span class="eyebrow">Learning Route</span>
            <h2>学习路径先建立系统感</h2>
          </div>
          <a class="button" href="learning-path.html">进入路径页</a>
        </div>
        <div class="grid">
          <article class="card">
            <h3>认识机器人</h3>
            <p>理解机器人由感知、控制、执行和供电组成，先知道每个部分解决什么问题。</p>
          </article>
          <article class="card">
            <h3>程序控制硬件</h3>
            <p>用变量、条件、循环和函数描述机器人行为，让动作不再只是手动触发。</p>
          </article>
          <article class="card">
            <h3>项目闭环</h3>
            <p>用模拟项目练习读取环境、判断状态、执行动作和排查问题。</p>
          </article>
        </div>
      </section>

      <section class="section">
        <div class="section-heading">
          <div>
            <span class="eyebrow">Featured Lessons</span>
            <h2>推荐课程章节</h2>
          </div>
          <a class="button" href="courses.html">查看全部课程</a>
        </div>
        <div class="grid">
          <article class="card">
            <h3>机器人是什么</h3>
            <p>用输入、处理、输出的模型拆解机器人系统。</p>
            <div class="tag-list"><span class="tag">基础概念</span><span class="tag">系统认知</span></div>
          </article>
          <article class="card">
            <h3>传感器如何读取世界</h3>
            <p>理解距离、光线、温度等信息如何变成程序可以判断的数据。</p>
            <div class="tag-list"><span class="tag">传感器</span><span class="tag">输入</span></div>
          </article>
          <article class="card">
            <h3>调试不是碰运气</h3>
            <p>学习从现象、日志、假设和验证入手定位问题。</p>
            <div class="tag-list"><span class="tag">调试方法</span><span class="tag">安全</span></div>
          </article>
        </div>
      </section>

      <section class="section">
        <div class="section-heading">
          <div>
            <span class="eyebrow">Projects</span>
            <h2>项目实战从模拟开始</h2>
          </div>
          <a class="button" href="projects.html">查看项目实战</a>
        </div>
        <div class="grid two">
          <article class="card">
            <h3>避障小车逻辑模拟</h3>
            <p>让机器人根据前方距离决定前进、停止或转向。</p>
          </article>
          <article class="card">
            <h3>机械臂动作序列</h3>
            <p>把复杂动作拆成多个可理解、可调试的步骤。</p>
          </article>
        </div>
      </section>
    </main>

    <footer class="footer">
      <p>RoboForge Lab | 面向零基础的机器人硬件开发教程</p>
    </footer>
    <button class="back-to-top" type="button" data-back-to-top>顶部</button>
    <script src="assets/app.js"></script>
  </body>
</html>
```

- [ ] **Step 2: Run verification to confirm remaining pages are still missing**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-site.ps1
```

Expected: FAIL with missing messages for `learning-path.html`, `courses.html`, `projects.html`, and `resources.html`; `index.html` content marker checks pass.

- [ ] **Step 3: Commit home page**

Run:

```powershell
git add index.html
git commit -m "feat: add robotics tutorial home page"
```

Expected: commit succeeds.

---

### Task 4: Learning Path Page

**Files:**
- Create: `learning-path.html`

- [ ] **Step 1: Create learning path page**

Create `learning-path.html` with this content:

```html
<!doctype html>
<html lang="zh-CN">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>学习路径 | RoboForge Lab</title>
    <meta name="description" content="机器人硬件开发零基础学习路径，从认识机器人到综合项目。">
    <link rel="stylesheet" href="assets/styles.css">
  </head>
  <body>
    <header class="site-header">
      <nav class="nav" aria-label="主导航">
        <a class="brand" href="index.html"><span class="brand-mark">RF</span><span>RoboForge Lab</span></a>
        <button class="nav-toggle" type="button" data-nav-toggle aria-expanded="false">菜单</button>
        <div class="nav-links" data-nav-links>
          <a data-nav href="index.html">首页</a>
          <a data-nav href="learning-path.html">学习路径</a>
          <a data-nav href="courses.html">课程</a>
          <a data-nav href="projects.html">项目</a>
          <a data-nav href="resources.html">资源</a>
        </div>
      </nav>
    </header>

    <main>
      <section class="page-hero">
        <div class="section">
          <span class="eyebrow">Step By Step</span>
          <h1>学习路径</h1>
          <p class="lead">先理解机器人系统，再学习编程、传感器、执行器、控制逻辑，最后用综合项目串起来。</p>
        </div>
      </section>

      <section class="section path">
        <article class="path-step">
          <div class="step-index">01</div>
          <div>
            <h3>认识机器人</h3>
            <p>目标：知道机器人不是单个零件，而是感知、控制、执行和供电协同工作的系统。</p>
            <div class="tag-list"><span class="tag">输入</span><span class="tag">处理</span><span class="tag">输出</span></div>
          </div>
        </article>
        <article class="path-step">
          <div class="step-index">02</div>
          <div>
            <h3>编程基础</h3>
            <p>目标：掌握变量、条件、循环和函数，用程序描述机器人在不同状态下的行为。</p>
            <div class="tag-list"><span class="tag">变量</span><span class="tag">条件</span><span class="tag">循环</span></div>
          </div>
        </article>
        <article class="path-step">
          <div class="step-index">03</div>
          <div>
            <h3>电子与传感器</h3>
            <p>目标：理解电源、信号和传感器读数，知道机器人如何把环境变化变成数据。</p>
            <div class="tag-list"><span class="tag">电源</span><span class="tag">信号</span><span class="tag">传感器</span></div>
          </div>
        </article>
        <article class="path-step">
          <div class="step-index">04</div>
          <div>
            <h3>执行器与运动</h3>
            <p>目标：理解电机、舵机、速度、方向和动作序列，把程序决策变成真实动作。</p>
            <div class="tag-list"><span class="tag">电机</span><span class="tag">舵机</span><span class="tag">运动</span></div>
          </div>
        </article>
        <article class="path-step">
          <div class="step-index">05</div>
          <div>
            <h3>控制逻辑</h3>
            <p>目标：把读取环境、判断状态、执行动作放入持续循环，形成机器人行为闭环。</p>
            <div class="tag-list"><span class="tag">状态</span><span class="tag">控制循环</span><span class="tag">决策</span></div>
          </div>
        </article>
        <article class="path-step">
          <div class="step-index">06</div>
          <div>
            <h3>综合项目</h3>
            <p>目标：用避障、巡线、机械臂或环境监测项目，把前面的概念组合成完整练习。</p>
            <div class="tag-list"><span class="tag">项目实战</span><span class="tag">调试</span><span class="tag">复盘</span></div>
          </div>
        </article>
      </section>
    </main>

    <footer class="footer"><p>RoboForge Lab | 学习路径</p></footer>
    <button class="back-to-top" type="button" data-back-to-top>顶部</button>
    <script src="assets/app.js"></script>
  </body>
</html>
```

- [ ] **Step 2: Run verification to confirm remaining pages are still missing**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-site.ps1
```

Expected: FAIL with missing messages for `courses.html`, `projects.html`, and `resources.html`; `learning-path.html` content marker checks pass.

- [ ] **Step 3: Commit learning path page**

Run:

```powershell
git add learning-path.html
git commit -m "feat: add learning path page"
```

Expected: commit succeeds.

---

### Task 5: Courses Page

**Files:**
- Create: `courses.html`

- [ ] **Step 1: Create courses page**

Create `courses.html` with this content:

```html
<!doctype html>
<html lang="zh-CN">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>课程章节 | RoboForge Lab</title>
    <meta name="description" content="机器人硬件开发零基础课程章节，覆盖基础概念、编程、传感器、运动控制和调试方法。">
    <link rel="stylesheet" href="assets/styles.css">
  </head>
  <body>
    <header class="site-header">
      <nav class="nav" aria-label="主导航">
        <a class="brand" href="index.html"><span class="brand-mark">RF</span><span>RoboForge Lab</span></a>
        <button class="nav-toggle" type="button" data-nav-toggle aria-expanded="false">菜单</button>
        <div class="nav-links" data-nav-links>
          <a data-nav href="index.html">首页</a>
          <a data-nav href="learning-path.html">学习路径</a>
          <a data-nav href="courses.html">课程</a>
          <a data-nav href="projects.html">项目</a>
          <a data-nav href="resources.html">资源</a>
        </div>
      </nav>
    </header>

    <main>
      <section class="page-hero">
        <div class="section">
          <span class="eyebrow">Course Catalog</span>
          <h1>课程章节</h1>
          <p class="lead">每一章都先讲问题，再讲做法，最后给一个能练习的机器人场景。</p>
        </div>
      </section>

      <section class="section">
        <div class="filters" aria-label="课程分组筛选">
          <button class="filter-button active" type="button" data-filter="all">全部</button>
          <button class="filter-button" type="button" data-filter="concept">基础概念</button>
          <button class="filter-button" type="button" data-filter="programming">编程入门</button>
          <button class="filter-button" type="button" data-filter="hardware">硬件认知</button>
          <button class="filter-button" type="button" data-filter="control">控制与调试</button>
        </div>

        <div class="grid">
          <article class="course-card" data-course-group="concept">
            <h3>机器人是什么</h3>
            <p>用输入、处理、输出和反馈理解机器人系统。</p>
            <div class="tag-list"><span class="tag">基础概念</span><span class="tag">20 分钟</span></div>
          </article>
          <article class="course-card" data-course-group="concept">
            <h3>机器人系统由哪些部分组成</h3>
            <p>拆解控制器、传感器、执行器、电源和结构件的职责。</p>
            <div class="tag-list"><span class="tag">系统认知</span><span class="tag">25 分钟</span></div>
          </article>
          <article class="course-card" data-course-group="programming">
            <h3>程序如何控制硬件</h3>
            <p>理解代码、信号和动作之间的关系，不先绑定具体开发板。</p>
            <div class="tag-list"><span class="tag">编程入门</span><span class="tag">30 分钟</span></div>
          </article>
          <article class="course-card" data-course-group="programming">
            <h3>条件、循环和函数</h3>
            <p>把机器人行为拆成可以重复执行和独立调试的小逻辑。</p>
            <div class="tag-list"><span class="tag">控制流程</span><span class="tag">35 分钟</span></div>
          </article>
          <article class="course-card" data-course-group="hardware">
            <h3>电源、信号和输入输出</h3>
            <p>理解为什么硬件需要稳定供电，以及信号如何表达状态。</p>
            <div class="tag-list"><span class="tag">电子基础</span><span class="tag">30 分钟</span></div>
          </article>
          <article class="course-card" data-course-group="hardware">
            <h3>传感器如何读取世界</h3>
            <p>从距离、光线和温度例子理解传感器读数和阈值判断。</p>
            <div class="tag-list"><span class="tag">传感器</span><span class="tag">35 分钟</span></div>
          </article>
          <article class="course-card" data-course-group="control">
            <h3>电机、舵机和动作序列</h3>
            <p>理解执行器如何把控制指令转成运动。</p>
            <div class="tag-list"><span class="tag">运动控制</span><span class="tag">40 分钟</span></div>
          </article>
          <article class="course-card" data-course-group="control">
            <h3>调试方法</h3>
            <p>用观察、日志、假设和验证定位机器人项目中的问题。</p>
            <div class="tag-list"><span class="tag">调试方法</span><span class="tag">30 分钟</span></div>
          </article>
        </div>
      </section>
    </main>

    <footer class="footer"><p>RoboForge Lab | 课程章节</p></footer>
    <button class="back-to-top" type="button" data-back-to-top>顶部</button>
    <script src="assets/app.js"></script>
  </body>
</html>
```

- [ ] **Step 2: Run verification to confirm remaining pages are still missing**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-site.ps1
```

Expected: FAIL with missing messages for `projects.html` and `resources.html`; `courses.html` content marker checks pass.

- [ ] **Step 3: Commit courses page**

Run:

```powershell
git add courses.html
git commit -m "feat: add courses page"
```

Expected: commit succeeds.

---

### Task 6: Projects Page

**Files:**
- Create: `projects.html`

- [ ] **Step 1: Create projects page**

Create `projects.html` with this content:

```html
<!doctype html>
<html lang="zh-CN">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>项目实战 | RoboForge Lab</title>
    <meta name="description" content="机器人硬件开发零基础项目实战，包含避障小车、巡线机器人、机械臂动作序列和环境监测机器人。">
    <link rel="stylesheet" href="assets/styles.css">
  </head>
  <body>
    <header class="site-header">
      <nav class="nav" aria-label="主导航">
        <a class="brand" href="index.html"><span class="brand-mark">RF</span><span>RoboForge Lab</span></a>
        <button class="nav-toggle" type="button" data-nav-toggle aria-expanded="false">菜单</button>
        <div class="nav-links" data-nav-links>
          <a data-nav href="index.html">首页</a>
          <a data-nav href="learning-path.html">学习路径</a>
          <a data-nav href="courses.html">课程</a>
          <a data-nav href="projects.html">项目</a>
          <a data-nav href="resources.html">资源</a>
        </div>
      </nav>
    </header>

    <main>
      <section class="page-hero">
        <div class="section">
          <span class="eyebrow">Project Lab</span>
          <h1>项目实战</h1>
          <p class="lead">每个项目都先用模拟逻辑练习，再给出可选硬件延伸方向，避免一开始被接线和型号卡住。</p>
        </div>
      </section>

      <section class="section">
        <div class="grid two">
          <article class="project-card">
            <h3>避障小车逻辑模拟</h3>
            <p>目标：根据前方距离决定前进、停止或转向。</p>
            <div class="tag-list"><span class="tag">难度：入门</span><span class="tag">45 分钟</span><span class="tag">条件判断</span></div>
            <button class="project-toggle" type="button" data-project-toggle aria-expanded="false">查看步骤</button>
            <div class="project-details">
              <p>步骤：定义距离阈值；读取模拟距离；判断是否危险；输出前进、停止或转向动作。硬件延伸：超声波传感器、电机驱动、小车底盘。</p>
            </div>
          </article>
          <article class="project-card">
            <h3>巡线机器人算法</h3>
            <p>目标：根据左右传感器状态修正运动方向。</p>
            <div class="tag-list"><span class="tag">难度：入门</span><span class="tag">50 分钟</span><span class="tag">状态判断</span></div>
            <button class="project-toggle" type="button" data-project-toggle aria-expanded="false">查看步骤</button>
            <div class="project-details">
              <p>步骤：定义黑线检测状态；判断偏左、偏右或居中；输出转向策略。硬件延伸：红外巡线传感器、双电机底盘。</p>
            </div>
          </article>
          <article class="project-card">
            <h3>机械臂动作序列</h3>
            <p>目标：把抓取动作拆成可执行、可调试的序列。</p>
            <div class="tag-list"><span class="tag">难度：基础</span><span class="tag">60 分钟</span><span class="tag">函数拆分</span></div>
            <button class="project-toggle" type="button" data-project-toggle aria-expanded="false">查看步骤</button>
            <div class="project-details">
              <p>步骤：定义初始位、接近、抓取、抬起和释放动作；逐步验证每个动作。硬件延伸：舵机、机械臂套件、外部电源。</p>
            </div>
          </article>
          <article class="project-card">
            <h3>环境监测机器人</h3>
            <p>目标：读取环境数据并根据阈值输出提示或动作。</p>
            <div class="tag-list"><span class="tag">难度：基础</span><span class="tag">55 分钟</span><span class="tag">传感器</span></div>
            <button class="project-toggle" type="button" data-project-toggle aria-expanded="false">查看步骤</button>
            <div class="project-details">
              <p>步骤：读取模拟温度或光照；设置安全范围；判断是否报警；记录状态变化。硬件延伸：温湿度传感器、光照传感器、蜂鸣器或屏幕。</p>
            </div>
          </article>
        </div>
      </section>
    </main>

    <footer class="footer"><p>RoboForge Lab | 项目实战</p></footer>
    <button class="back-to-top" type="button" data-back-to-top>顶部</button>
    <script src="assets/app.js"></script>
  </body>
</html>
```

- [ ] **Step 2: Run verification to confirm resources page is still missing**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-site.ps1
```

Expected: FAIL with missing message for `resources.html`; `projects.html` content marker checks pass.

- [ ] **Step 3: Commit projects page**

Run:

```powershell
git add projects.html
git commit -m "feat: add projects page"
```

Expected: commit succeeds.

---

### Task 7: Resources Page

**Files:**
- Create: `resources.html`

- [ ] **Step 1: Create resources page**

Create `resources.html` with this content:

```html
<!doctype html>
<html lang="zh-CN">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>资源页 | RoboForge Lab</title>
    <meta name="description" content="机器人硬件开发零基础资源页，包含术语表、入门工具、硬件类型、仿真工具和下一步学习路线。">
    <link rel="stylesheet" href="assets/styles.css">
  </head>
  <body>
    <header class="site-header">
      <nav class="nav" aria-label="主导航">
        <a class="brand" href="index.html"><span class="brand-mark">RF</span><span>RoboForge Lab</span></a>
        <button class="nav-toggle" type="button" data-nav-toggle aria-expanded="false">菜单</button>
        <div class="nav-links" data-nav-links>
          <a data-nav href="index.html">首页</a>
          <a data-nav href="learning-path.html">学习路径</a>
          <a data-nav href="courses.html">课程</a>
          <a data-nav href="projects.html">项目</a>
          <a data-nav href="resources.html">资源</a>
        </div>
      </nav>
    </header>

    <main>
      <section class="page-hero">
        <div class="section">
          <span class="eyebrow">Reference Dock</span>
          <h1>资源页</h1>
          <p class="lead">把学习中经常遇到的术语、工具和下一步路线集中放在这里，方便反复查阅。</p>
        </div>
      </section>

      <section class="section">
        <div class="section-heading">
          <div>
            <span class="eyebrow">Glossary</span>
            <h2>术语表</h2>
          </div>
        </div>
        <div class="grid">
          <article class="resource-item"><h3>传感器</h3><p>把环境信息转换成程序可以读取的数据，例如距离、光线、温度。</p></article>
          <article class="resource-item"><h3>执行器</h3><p>根据控制信号产生动作的部件，例如电机、舵机、蜂鸣器。</p></article>
          <article class="resource-item"><h3>控制循环</h3><p>持续读取环境、判断状态并执行动作的机器人基本运行方式。</p></article>
        </div>
      </section>

      <section class="section">
        <div class="grid two">
          <article class="resource-item">
            <h3>入门工具建议</h3>
            <p>先准备文本编辑器、流程图工具和仿真环境。真正购买硬件前，先用模拟数据练习控制逻辑。</p>
            <div class="tag-list"><span class="tag">编辑器</span><span class="tag">流程图</span><span class="tag">仿真</span></div>
          </article>
          <article class="resource-item">
            <h3>硬件类型概览</h3>
            <p>开发板负责运行程序，传感器负责输入，执行器负责输出，电源负责稳定供电，结构件负责承载。</p>
            <div class="tag-list"><span class="tag">开发板</span><span class="tag">传感器</span><span class="tag">执行器</span></div>
          </article>
          <article class="resource-item">
            <h3>仿真工具方向</h3>
            <p>可以从流程图、伪代码、网页模拟器和机器人仿真软件开始，先验证逻辑，再连接真实硬件。</p>
            <div class="tag-list"><span class="tag">伪代码</span><span class="tag">网页模拟</span><span class="tag">机器人仿真</span></div>
          </article>
          <article class="resource-item">
            <h3>下一步学习路线</h3>
            <p>完成通用入门后，可以选择 Arduino/ESP32 路线学习底层控制，或选择树莓派路线学习视觉和 AI 应用。</p>
            <div class="tag-list"><span class="tag">Arduino</span><span class="tag">ESP32</span><span class="tag">树莓派</span></div>
          </article>
        </div>
      </section>
    </main>

    <footer class="footer"><p>RoboForge Lab | 资源页</p></footer>
    <button class="back-to-top" type="button" data-back-to-top>顶部</button>
    <script src="assets/app.js"></script>
  </body>
</html>
```

- [ ] **Step 2: Run verification to confirm the full site passes**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-site.ps1
```

Expected: PASS with `Site verification passed: required files, links, assets, and content markers are present.`

- [ ] **Step 3: Commit resources page**

Run:

```powershell
git add resources.html
git commit -m "feat: add resources page"
```

Expected: commit succeeds.

---

### Task 8: Final Responsive And Link Review

**Files:**
- Modify if needed: `assets/styles.css`
- Modify if needed: `index.html`
- Modify if needed: `learning-path.html`
- Modify if needed: `courses.html`
- Modify if needed: `projects.html`
- Modify if needed: `resources.html`

- [ ] **Step 1: Run full static verification**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-site.ps1
```

Expected: PASS with `Site verification passed: required files, links, assets, and content markers are present.`

- [ ] **Step 2: Check working tree**

Run:

```powershell
git status --short
```

Expected: no unstaged implementation files except intentional final adjustments.

- [ ] **Step 3: Manually inspect the site in a browser**

Open:

```text
E:\workspace\my-first-try\index.html
```

Check:

- Header navigation links load each page.
- Home hero, learning console, cards, and footer are visible.
- Learning path stages are readable.
- Courses filter buttons show and hide course cards.
- Project "查看步骤" buttons expand and collapse details.
- Resource sections are readable.
- Narrow browser width does not create obvious overlap or horizontal scrolling.

- [ ] **Step 4: Commit final adjustments if any were made**

If Step 3 required edits, run:

```powershell
git add index.html learning-path.html courses.html projects.html resources.html assets/styles.css assets/app.js
git commit -m "fix: polish responsive site behavior"
```

Expected: commit succeeds if there were edits. If no edits were made, skip this commit.

---

## Self-Review Notes

- Spec coverage: The plan implements the five requested pages, shared static assets, light JavaScript interaction, future-tech visual style, responsive layout, and verification checks for files, links, assets, and beginner content markers.
- Scope control: The plan does not add login, backend, cloud progress, online code sandbox, hardware-specific full course binding, or generated wiring diagrams.
- TDD fit: The verification script is written first and expected to fail before implementation files exist; each page is added incrementally and checked against the same script.
