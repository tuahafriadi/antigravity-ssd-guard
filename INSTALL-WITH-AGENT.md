# SSD Build Guard: Install via Antigravity Agent

**English** | [Bahasa Indonesia](INSTALL-WITH-AGENT.id.md)

Usage: download this file, then send the following prompt in an Antigravity chat:

> Read `INSTALL-WITH-AGENT.md` and install SSD Build Guard following its instructions.

---

## Instructions for the agent

You are installing a global rule plugin called **SSD Build Guard** on this Windows host.
Follow these steps exactly. Do not skip the confirmation step.

1. **Detect drives.** Run a read-only PowerShell command to list fixed drives with free space and,
   if available, media type (`Get-PhysicalDisk` / `Get-Partition`). Identify the system drive (`$env:SystemDrive`).
2. **Ask the user** which drive letter is the HDD for build caches. Suggest one if a non-system HDD is detected.
   Also confirm the threshold (default 500 MB) and minimum SSD free space (default 20 GB).
   Do not continue until the user answers.
3. **Check for an existing install** at `%USERPROFILE%\.gemini\config\plugins\ssd-build-guard\`.
   If it exists, back it up to `ssd-build-guard.bak-<timestamp>` before writing.
4. **Create these files** (UTF-8 without BOM), replacing `{{HDD}}`, `{{SYS}}`, `{{MB}}`, `{{GB}}`
   with the HDD letter, system drive letter, threshold MB, and minimum free GB:
   - `%USERPROFILE%\.gemini\config\plugins\ssd-build-guard\plugin.json`
   - `%USERPROFILE%\.gemini\config\plugins\ssd-build-guard\rules\AGENTS.md`
5. **Create folders** `{{HDD}}:\BuildCache\` and `{{HDD}}:\Rust\target-cache\`.
6. **Do NOT** set global environment variables, move existing caches, or delete anything unless the user asks separately.
7. **Tell the user** to restart Antigravity and confirm "SSD Build Guard" is enabled under Customizations / Plugins.

### plugin.json

```json
{
  "name": "ssd-build-guard",
  "displayName": "SSD Build Guard",
  "version": "1.0.0",
  "description": "Global rule: the agent must ask before builds or installs over {{MB}} MB and offer to redirect caches to the HDD ({{HDD}}:).",
  "suggestedPrompts": [
    "Check SSD free space and current project build cache sizes",
    "Configure this project to use Option A (HDD {{HDD}}:)",
    "Clean intermediate build caches without deleting source code or release artifacts"
  ]
}
```

### rules/AGENTS.md

```markdown
# SSD Build & Storage Guard (Host Policy)

Enforce this storage policy across ALL projects and sessions on this host.

## Drive Roles
- `{{SYS}}:\` (SSD): OS, active source code, and only user-approved performance builds. Minimize heavy writes (TBW) and keep free space healthy.
- `{{HDD}}:\` (HDD): shared build caches, heavy intermediate artifacts, and large dependency stores.

## Mandatory Verification Gate (> {{MB}} MB)
Before ANY compile, build, debug, bundle, package, deploy, docker build, or dependency install
(Rust/Cargo, Tauri, Android/Gradle, Flutter, Electron/Node, Python venv/PyInstaller/ML, etc.)
where the estimated cache, dependency folder, or generated artifacts exceed **{{MB}} MB**
(or whenever `{{SYS}}:\` free space is below {{GB}} GB):

1. STOP and ask the user first. Never silently run heavy builds or installs on `{{SYS}}:\`,
   unless the project is listed under Pre-Approved SSD Projects or the user already chose an option in the current task.
2. Show the estimated size and current `{{SYS}}:\` free space, then offer:
   - **Option A - HDD (`{{HDD}}:\`) [Recommended]**
     - Standard Rust/Cargo: run with `CARGO_TARGET_DIR={{HDD}}:\Rust\target-cache`; copy final release binaries back to the project if needed.
     - Tauri or scripts that hardcode a local `target/`: create an NTFS junction
       `cmd /c mklink /J target "{{HDD}}:\Rust\targets\<project>"` so scripts work unchanged while writes go to `{{HDD}}:\`.
     - Non-Rust (Gradle, Python venv, node_modules, PyInstaller, Docker): redirect to `{{HDD}}:\BuildCache\<project>\`
       via env vars (`GRADLE_USER_HOME`, `PIP_CACHE_DIR`, `UV_CACHE_DIR`, `npm_config_cache`) or a junction.
   - **Option B - SSD (`{{SYS}}:\`)**
     - Only after explicit user confirmation. After release artifacts are produced, offer to clean
       intermediate caches (`deps/`, `incremental/`, `build/`, `debug/`, `node_modules/`, `.venv/`).

## Pre-Approved SSD Projects
<!-- Add absolute project paths that may always build on the SSD without asking, one per line. -->
- (none)

## Lightweight Work (< {{MB}} MB)
Normal code edits, small scripts, static web assets, and documentation need no prompt.

## Cleanup Safety
- Never delete source code, release deliverables (`.exe`, `.msi`, `.apk`, `.zip`, `dist/`, `bundle/`),
  or Antigravity state (`~/.gemini/antigravity/brain`, `conversations`, `~/.gemini/config`).
- Never run a blind `cargo clean` without first preserving final build outputs in `target/`.
- Never run zero-fill shredders or `cipher /w` on the SSD; normal deletion plus Windows TRIM is enough.
```
