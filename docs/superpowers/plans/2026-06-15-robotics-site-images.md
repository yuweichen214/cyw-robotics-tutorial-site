# Robotics Site Images Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add local generated images to the robotics tutorial site homepage, featured lessons, and project cards.

**Architecture:** Generate eight project-bound raster images, save them under `assets/images/`, and reference them from static HTML. Shared CSS adds reusable media components, and the existing PowerShell verifier is extended to check image paths and `alt` text.

**Tech Stack:** Static HTML, CSS, vanilla JavaScript, local PNG image assets, PowerShell verification, built-in image generation.

---

## File Structure

- Create: `assets/images/hero-robotics-lab.png`
- Create: `assets/images/lesson-robot-system.png`
- Create: `assets/images/lesson-sensors.png`
- Create: `assets/images/lesson-debugging.png`
- Create: `assets/images/project-obstacle-car.png`
- Create: `assets/images/project-line-tracker.png`
- Create: `assets/images/project-robot-arm.png`
- Create: `assets/images/project-environment-monitor.png`
- Modify: `index.html`
- Modify: `projects.html`
- Modify: `assets/styles.css`
- Modify: `tools/verify-site.ps1`

Use generated local PNG assets for this pass. Do not reference external image URLs from HTML. Keep all images consistent with the existing dark robotics lab style, but avoid placing text inside generated images because model-rendered text is unreliable.

Before execution, preserve any existing user edits in `index.html`. Leave the untracked `6.15 netlify/` deployment folder untouched and do not stage it.

---

### Task 1: Generate Local Image Assets

**Files:**
- Create: `assets/images/hero-robotics-lab.png`
- Create: `assets/images/lesson-robot-system.png`
- Create: `assets/images/lesson-sensors.png`
- Create: `assets/images/lesson-debugging.png`
- Create: `assets/images/project-obstacle-car.png`
- Create: `assets/images/project-line-tracker.png`
- Create: `assets/images/project-robot-arm.png`
- Create: `assets/images/project-environment-monitor.png`

Required skill for this task: `imagegen`. Use the built-in `image_gen` tool, then copy or move each selected output from the default generated image location into the exact workspace path listed below. Do not leave project-referenced assets only under `$CODEX_HOME`.

- [ ] **Step 1: Create `assets/images/`**

Run:

```powershell
New-Item -ItemType Directory -Force assets/images | Out-Null
```

Expected: directory exists.

- [ ] **Step 2: Generate `hero-robotics-lab.png`**

Use built-in image generation with this prompt:

```text
Use case: scientific-educational
Asset type: website homepage hero image
Primary request: A visually polished robotics learning lab for beginner hardware development.
Scene/backdrop: dark modern electronics workbench with a small wheeled robot, microcontroller board, sensor modules, diagnostic monitor glow, neat wires, and a clean learning environment.
Subject: beginner-friendly robotics hardware development setup.
Style/medium: high-quality 3D illustration with realistic materials, not a flat icon.
Composition/framing: wide landscape composition, no text, no logos, centered robot with surrounding hardware details.
Lighting/mood: dark lab lighting with cyan, green, and subtle amber highlights.
Color palette: dark navy base, cyan interface glow, green signal accents, small amber highlights.
Constraints: no readable text, no watermark, no brand logos, no humans, no cluttered mess.
Avoid: external trademarks, fake UI text, oversized decorative gradients.
```

Save the selected result as:

```text
assets/images/hero-robotics-lab.png
```

Expected: image file exists and visually reads as a robotics learning lab.

- [ ] **Step 3: Generate `lesson-robot-system.png`**

Use built-in image generation with this prompt:

```text
Use case: scientific-educational
Asset type: homepage lesson card image
Primary request: A visual explanation of a robot system made from sensing, control, and action modules.
Scene/backdrop: compact tabletop robotics diagram scene using hardware modules instead of text labels.
Subject: sensor node connected to a controller board and actuator output, arranged as a clear system flow.
Style/medium: high-quality 3D educational illustration.
Composition/framing: landscape card image, clean module layout, no written labels.
Lighting/mood: focused studio lighting with subtle cyan and green signal paths.
Color palette: dark base, cyan signal lines, green status LEDs, neutral metal and plastic parts.
Constraints: no readable text, no watermark, no logos.
Avoid: confusing wiring, fantasy robots, decorative-only abstract shapes.
```

Save the selected result as:

```text
assets/images/lesson-robot-system.png
```

Expected: image file exists and clearly suggests input, processing, and output hardware.

- [ ] **Step 4: Generate `lesson-sensors.png`**

Use built-in image generation with this prompt:

```text
Use case: scientific-educational
Asset type: homepage lesson card image
Primary request: Sensor modules reading distance, light, and temperature for a small robot.
Scene/backdrop: close-up tabletop electronics scene with ultrasonic sensor, light sensor, temperature sensor, and a small robot chassis nearby.
Subject: robot sensing the surrounding environment through several modules.
Style/medium: high-quality 3D illustration with realistic hardware detail.
Composition/framing: landscape card image, sensors in the foreground, robot partially visible in the background.
Lighting/mood: precise technical lighting, cyan measurement beams, green indicator lights.
Color palette: dark workbench, cyan sensing beams, green LEDs, small amber highlights.
Constraints: no readable text, no watermark, no brand logos.
Avoid: medical equipment, drones, human faces, messy cables.
```

Save the selected result as:

```text
assets/images/lesson-sensors.png
```

Expected: image file exists and visually communicates robot sensors.

- [ ] **Step 5: Generate `lesson-debugging.png`**

Use built-in image generation with this prompt:

```text
Use case: scientific-educational
Asset type: homepage lesson card image
Primary request: Robot debugging and diagnostics without relying on readable text.
Scene/backdrop: small robot connected to a laptop-like diagnostic console with abstract charts and status lights.
Subject: debugging workflow for robotics hardware and control logic.
Style/medium: polished 3D educational illustration.
Composition/framing: landscape card image, robot and diagnostic screen both visible, no readable screen text.
Lighting/mood: calm technical scene with cyan display glow and green status indicators.
Color palette: dark navy, cyan UI glow, green success indicators, amber warning accent.
Constraints: no readable text, no watermark, no brand logos.
Avoid: red error-heavy disaster mood, cluttered desk, human hands.
```

Save the selected result as:

```text
assets/images/lesson-debugging.png
```

Expected: image file exists and suggests diagnostics, logging, and testing.

- [ ] **Step 6: Generate `project-obstacle-car.png`**

Use built-in image generation with this prompt:

```text
Use case: scientific-educational
Asset type: project card image
Primary request: A beginner obstacle-avoidance robot car using distance sensing.
Scene/backdrop: dark tabletop test track with a small wheeled robot approaching simple blocks.
Subject: compact two-wheel robot car with front distance sensor and microcontroller board.
Style/medium: high-quality 3D hardware illustration.
Composition/framing: landscape card image, robot angled toward viewer, obstacle visible ahead.
Lighting/mood: energetic but clean technical lighting.
Color palette: dark track, cyan sensor beam, green board LEDs, amber edge highlights.
Constraints: no readable text, no watermark, no brand logos.
Avoid: toy branding, battle robot design, humans.
```

Save the selected result as:

```text
assets/images/project-obstacle-car.png
```

Expected: image file exists and reads as an obstacle-avoidance car project.

- [ ] **Step 7: Generate `project-line-tracker.png`**

Use built-in image generation with this prompt:

```text
Use case: scientific-educational
Asset type: project card image
Primary request: A line-following robot tracking a black line on a test course.
Scene/backdrop: clean tabletop track with a bold black line path.
Subject: small educational robot with underside or front line sensors following the path.
Style/medium: high-quality 3D hardware illustration.
Composition/framing: landscape card image, robot moving along curved black line, sensors implied by light beams.
Lighting/mood: precise lab lighting with subtle motion energy.
Color palette: dark base, black line, cyan sensor glow, green status lights.
Constraints: no readable text, no watermark, no brand logos.
Avoid: racing cars, outdoor roads, human hands.
```

Save the selected result as:

```text
assets/images/project-line-tracker.png
```

Expected: image file exists and reads as a line-following robot project.

- [ ] **Step 8: Generate `project-robot-arm.png`**

Use built-in image generation with this prompt:

```text
Use case: scientific-educational
Asset type: project card image
Primary request: A small educational robotic arm performing a grab and release sequence.
Scene/backdrop: dark electronics workbench with simple blocks and a compact robot arm kit.
Subject: servo-driven robot arm with gripper, shown in a clear action pose.
Style/medium: high-quality 3D hardware illustration.
Composition/framing: landscape card image, arm centered, object held or about to be released.
Lighting/mood: focused technical lighting, calm learning environment.
Color palette: dark navy workbench, metal/plastic arm, cyan interface glow, amber highlights.
Constraints: no readable text, no watermark, no brand logos.
Avoid: industrial factory scale, human-like robot, unsafe machinery.
```

Save the selected result as:

```text
assets/images/project-robot-arm.png
```

Expected: image file exists and reads as a robotic arm sequence project.

- [ ] **Step 9: Generate `project-environment-monitor.png`**

Use built-in image generation with this prompt:

```text
Use case: scientific-educational
Asset type: project card image
Primary request: An environmental monitoring robot reading temperature and light data.
Scene/backdrop: tabletop robotics station with sensor mast, small screen-like panel with abstract graphics, and environmental sensor modules.
Subject: compact robot platform monitoring light and temperature.
Style/medium: high-quality 3D educational hardware illustration.
Composition/framing: landscape card image, robot platform in foreground, sensor indicators visible without readable text.
Lighting/mood: calm technical monitoring scene.
Color palette: dark base, cyan sensor arcs, green status LEDs, warm amber environmental glow.
Constraints: no readable text, no watermark, no brand logos.
Avoid: weather station tower, outdoor landscape, human faces.
```

Save the selected result as:

```text
assets/images/project-environment-monitor.png
```

Expected: image file exists and reads as an environment monitoring robot project.

- [ ] **Step 10: Run file existence check**

Run:

```powershell
$files = @(
  "assets/images/hero-robotics-lab.png",
  "assets/images/lesson-robot-system.png",
  "assets/images/lesson-sensors.png",
  "assets/images/lesson-debugging.png",
  "assets/images/project-obstacle-car.png",
  "assets/images/project-line-tracker.png",
  "assets/images/project-robot-arm.png",
  "assets/images/project-environment-monitor.png"
)
$missing = $files | Where-Object { -not (Test-Path -LiteralPath $_ -PathType Leaf) }
if ($missing) { $missing; exit 1 }
"Image asset files present."
```

Expected: `Image asset files present.`

- [ ] **Step 11: Commit image assets**

Run:

```powershell
git add assets/images
git commit -m "feat: add robotics image assets"
```

Expected: commit succeeds.

---

### Task 2: Image Verification

**Files:**
- Modify: `tools/verify-site.ps1`

- [ ] **Step 1: Extend verifier for local images**

Modify `tools/verify-site.ps1` so that, for every existing HTML page:

- It finds real `<img>` tags using the existing opening-tag parser.
- Every image has a non-empty `src`.
- Every image has a non-empty `alt`.
- Every image `src` is local. It must not match `^https?://`, `^//`, or `^data:`.
- Every local image `src` points to an existing file relative to the site root.

Add the image check after the existing page link checks inside the `foreach ($page in $pages)` loop:

```powershell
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
```

- [ ] **Step 2: Verify current site passes with assets present**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-site.ps1
```

Expected: PASS with `Site verification passed: required files, links, assets, and content markers are present.`

- [ ] **Step 3: Commit verifier update**

Run:

```powershell
git add tools/verify-site.ps1
git commit -m "test: verify local image assets"
```

Expected: commit succeeds.

---

### Task 3: Homepage Images

**Files:**
- Modify: `index.html`
- Modify: `assets/styles.css`

- [ ] **Step 1: Add reusable image styles**

Modify `assets/styles.css` with reusable media styles near the existing `.console` and card styles:

```css
.hero-visual-image {
  border-bottom: 1px solid var(--line);
  aspect-ratio: 3 / 2;
  overflow: hidden;
  background: rgba(7, 16, 24, 0.72);
}

.hero-visual-image img,
.card-media img {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.card-media {
  margin: -20px -20px 18px;
  aspect-ratio: 16 / 9;
  overflow: hidden;
  border-bottom: 1px solid var(--line);
  border-radius: 8px 8px 0 0;
  background: rgba(7, 16, 24, 0.72);
}
```

- [ ] **Step 2: Add homepage hero image**

In `index.html`, inside `<aside class="console" aria-label="机器人学习控制台">`, add the hero image before `.console-header`:

```html
<div class="hero-visual-image">
  <img src="assets/images/hero-robotics-lab.png" alt="机器人学习实验台与控制台示意图">
</div>
```

- [ ] **Step 3: Add featured lesson images**

In `index.html`, add `.card-media` blocks as the first child inside the three featured lesson cards.

For `机器人是什么`:

```html
<div class="card-media">
  <img src="assets/images/lesson-robot-system.png" alt="机器人系统由输入、处理和输出组成的示意图">
</div>
```

For `传感器如何读取世界`:

```html
<div class="card-media">
  <img src="assets/images/lesson-sensors.png" alt="传感器读取距离、光线和温度的示意图">
</div>
```

For `调试不是碰运气`:

```html
<div class="card-media">
  <img src="assets/images/lesson-debugging.png" alt="机器人调试控制台和状态检查示意图">
</div>
```

- [ ] **Step 4: Run verification**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-site.ps1
```

Expected: PASS.

- [ ] **Step 5: Commit homepage images**

Run:

```powershell
git add index.html assets/styles.css
git commit -m "feat: add homepage robotics images"
```

Expected: commit succeeds.

---

### Task 4: Project Images

**Files:**
- Modify: `projects.html`

- [ ] **Step 1: Add project card images**

In `projects.html`, add `.card-media` blocks as the first child inside each `.project-card`.

For `避障小车逻辑模拟`:

```html
<div class="card-media">
  <img src="assets/images/project-obstacle-car.png" alt="避障小车根据前方障碍调整方向的示意图">
</div>
```

For `巡线机器人算法`:

```html
<div class="card-media">
  <img src="assets/images/project-line-tracker.png" alt="巡线机器人沿黑色轨迹行驶的示意图">
</div>
```

For `机械臂动作序列`:

```html
<div class="card-media">
  <img src="assets/images/project-robot-arm.png" alt="机械臂执行抓取和释放动作序列的示意图">
</div>
```

For `环境监测机器人`:

```html
<div class="card-media">
  <img src="assets/images/project-environment-monitor.png" alt="环境监测机器人读取温度和光照数据的示意图">
</div>
```

- [ ] **Step 2: Run verification**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-site.ps1
```

Expected: PASS.

- [ ] **Step 3: Commit project images**

Run:

```powershell
git add projects.html
git commit -m "feat: add project card images"
```

Expected: commit succeeds.

---

### Task 5: Final Review

**Files:**
- Modify if needed: `index.html`
- Modify if needed: `projects.html`
- Modify if needed: `assets/styles.css`
- Modify if needed: `tools/verify-site.ps1`

- [ ] **Step 1: Run full verification**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-site.ps1
```

Expected: PASS.

- [ ] **Step 2: Check image references**

Run:

```powershell
Select-String -Path index.html,projects.html -Pattern '<img|assets/images|https?://|data:' -CaseSensitive:$false
```

Expected:

- All image `src` values use `assets/images/...`.
- No external image URLs.
- Each `<img>` has non-empty `alt`.

- [ ] **Step 3: Check Git status**

Run:

```powershell
git status --short
```

Expected: only pre-existing untracked deployment folders may remain, especially `?? "6.15 netlify/"`. No modified tracked site files should remain.

- [ ] **Step 4: Commit final adjustments if needed**

If edits were required during review:

```powershell
git add index.html projects.html assets/styles.css tools/verify-site.ps1 assets/images
git commit -m "fix: polish robotics image integration"
```

Expected: commit succeeds if there were edits. Skip this step if no edits were made.

---

## Self-Review Notes

- Spec coverage: The plan adds the homepage hero image, three homepage lesson images, four project images, local asset storage, shared media styles, image `alt` text, and verifier coverage for local image paths.
- Scope control: The plan does not add backend functionality, build tooling, external runtime image URLs, learning progress, or new site pages.
- Image source fit: The plan uses generated local PNG assets, which matches the spec requirement for an AI homepage image and allows consistent style for course and project images without external copyright risk.
- Verification: The existing static verifier remains the central proof, extended to cover local image references.
