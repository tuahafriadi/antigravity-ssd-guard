# SSD Build Guard for Antigravity

**English** | [Bahasa Indonesia](README.id.md)

A global Antigravity rule that makes the agent **ask before running builds or installs over 500 MB** and offer to redirect build caches and intermediate artifacts to a secondary HDD. This helps reduce SSD write wear (TBW) and keep system drive space healthy.

> Note: This is a **local rule plugin** installed under `%USERPROFILE%\.gemini\config\plugins\ssd-build-guard\`, not a conversation `brain` artifact.

## Installation (choose one)

### Option A: Automated PowerShell installer
1. Download [`install.ps1`](install.ps1).
2. Open PowerShell in the download folder and run:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\install.ps1
   ```
3. Enter your HDD drive letter (e.g. `D`). Optionally move global caches (`cargo`, `npm`, `pip`, `uv`, `gradle`) to the HDD.
4. Restart Antigravity and make sure **SSD Build Guard** is enabled under **Customizations / Plugins**.

Optional parameters:
```powershell
.\install.ps1 -HddDrive D -ThresholdMB 1000 -MinFreeGB 30
```

### Option B: Install via Antigravity agent (no script execution)
1. Download [`INSTALL-WITH-AGENT.md`](INSTALL-WITH-AGENT.md).
2. In an Antigravity chat, send:
   > *"Read `INSTALL-WITH-AGENT.md` and install SSD Build Guard following its instructions."*
3. Answer the agent's prompt about your HDD drive letter, then restart Antigravity.

## Verify installation
Ask your agent: *"Explain the active SSD guard policy on this host"*, or start a large `npm install` / `cargo build`. The agent should pause and offer **Option A (HDD)** vs **Option B (SSD)**.

## Uninstall
```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```
This removes the plugin folder only. Existing HDD caches and user environment variables are left untouched.

## Customization
Edit `%USERPROFILE%\.gemini\config\plugins\ssd-build-guard\rules\AGENTS.md` to adjust thresholds or add project paths under **Pre-Approved SSD Projects** (projects allowed to build on SSD without prompting).
