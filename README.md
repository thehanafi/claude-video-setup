# Claude Video Workshop — setup

One command installs everything you need to edit videos with Claude:

**Claude Code · Git · Node.js 22+ · FFmpeg · Python 3 · yt-dlp · Hyperframes · Hyperframes & Remotion skills for Claude**

It also creates a `claude-video-workshop` folder in your home folder. That folder is where you'll edit.

Setup takes about **10–20 minutes**, so please do it **before** the workshop. You need an internet connection and a **Claude Pro plan (or higher)**. The free plan doesn't include Claude Code.

---

## Mac

1. Open the **Terminal** app (press `⌘ + Space`, type *Terminal*, press Enter).
2. Copy this whole line, paste it into Terminal, and press Enter:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/thehanafi/claude-video-setup/main/install.sh)"
```

3. If it asks for your **password**, type your Mac login password and press Enter. Nothing appears while you type. That's normal.
4. Wait until you see **DONE**.

> Remotion needs macOS 15 (Sequoia) or newer. On older Macs, everything else still works.

## Windows 10 / 11

1. Click Start, type **PowerShell**, and open **Windows PowerShell**. You don't need to run it as Administrator.
2. Copy this whole line, paste it into PowerShell (right-click pastes), and press Enter:

```powershell
irm https://raw.githubusercontent.com/thehanafi/claude-video-setup/main/install.ps1 | iex
```

3. If Windows asks *"Do you want to allow this app to make changes?"*, click **Yes**. This can happen a few times.
4. Wait until you see **DONE**.

---

## After it's done

Close the window, open a **new** Terminal (Mac) or PowerShell (Windows) window, and type:

```bash
cd ~/claude-video-workshop
claude
```

The first time, Claude opens your browser to log in. After that, put your clips in the `inbox` folder and just ask, for example:

> *Cut the first 5 seconds off inbox/talk.mp4, make it vertical, and add subtitles.*

Finished videos go into the `output` folder.

### Check your setup

In the workshop folder, run `./check.sh` (Mac) or `powershell -ExecutionPolicy Bypass -File .\check.ps1` (Windows). Each item should show a tick.

### Something failed?

Run the same install command again. It skips whatever is already installed. If it still fails, show the trainer the window, or send the log file `claude-video-workshop-install.log` from your home folder.

---

## Already have Claude Code? Ask Claude to install it

Open Claude Code and say:

> *I'd like to install https://github.com/thehanafi/claude-video-setup*

### Instructions for Claude

If a user asks you to install this repository, set it up for them like this:

1. Find out their operating system.
2. **macOS or Linux:** run
   `/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/thehanafi/claude-video-setup/main/install.sh)"`.
   If it stops with exit code 2, a password is needed and you can't type it. Ask the user to paste that same line into the Terminal app themselves, and explain that this happens once.
   **Windows:** run in PowerShell
   `powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/thehanafi/claude-video-setup/main/install.ps1 | iex"`
   and tell the user to click **Yes** on any Windows permission pop-ups.
3. The installer takes 10–20 minutes. Run it in the background if you can and report progress.
4. When it finishes, summarise the final check in plain words. Then tell the user to open a new terminal, run `cd ~/claude-video-workshop`, and start `claude` there.

---

## What gets installed

| Tool | What it does |
|---|---|
| [Claude Code](https://code.claude.com/docs) | The AI that does the editing |
| Git + Git LFS | Downloads this workshop and the skills |
| Node.js 22+ | Runs Hyperframes and Remotion |
| FFmpeg | The video engine: cut, trim, join, convert, render |
| Python 3 | Runs small helper scripts |
| yt-dlp | Downloads videos from a link |
| [Hyperframes](https://hyperframes.heygen.com) | Turns HTML designs into video: captions, titles, motion graphics |
| Hyperframes skills | Teach Claude to use Hyperframes |
| [Remotion](https://www.remotion.dev) skills | Teach Claude to make videos with Remotion. Each project downloads Remotion itself when needed |
| Homebrew (Mac only) | Installs the tools above |

On Windows, the tools come from **winget**, which is built into Windows 10/11. If it's missing, install **App Installer** from the Microsoft Store.

**Remotion license:** Remotion is free for individuals and teams of up to 3 people. Larger companies need a [Company License](https://www.remotion.dev/docs/license).
