# A leaner Positron

RStudio and Positron are both fully supported in this lab. Use whichever you like; ask your mentor which one they can help with fastest.

The common complaint about Positron is clutter: it's built on the same base as VS Code, so it shows software-development tools you may never need. You can hide most of them. For everyday analysis you need six things: **files, editor, Console, Variables/Plots, Help, and Git**.

## Quick setup (about 5 minutes)

1. **The tutor skeleton does the first part for you.** Its `.vscode/settings.json` applies when you open the project folder. For other projects, copy that file, or paste its lines into your own settings (Command Palette → **Preferences: Open User Settings (JSON)**).
2. **Pick the layout.** Command Palette (`Cmd/Ctrl+Shift+P`) → **Customize Layout…** → **Stacked**. That's editor on top, Console below, Variables and Plots on the right. Come back here any time a pane goes missing.
3. **Hide icons you don't use.** Right-click the row of icons above the file list and untick what you don't need. Keep **Explorer**, **Search**, **Source Control** (Git) and the **assistant**. Nothing is uninstalled; right-click to bring an icon back.
4. **Coming from RStudio?** Command Palette → **Welcome: Open Walkthrough…** → *Migrating from RStudio to Positron*.

## What the settings do

| Setting | Effect |
|---|---|
| `workbench.activityBar.location: "top"` | Moves the icon strip from the far-left edge to a small row above the file list |
| `workbench.startupEditor: "none"` | No welcome page at startup |
| `workbench.tips.enabled: false` | No tips in the empty editor |
| `workbench.navigationControl.enabled: false` | Removes back/forward arrows from the title bar |
| `breadcrumbs.enabled: false` | Removes the file-path strip above your code |
| `editor.minimap.enabled: false` | Removes the miniature code preview |
| `editor.stickyScroll.enabled: false` | Stops headings pinning to the top as you scroll |
| `workbench.keybindings.rstudioKeybindings: true` | Turns on RStudio keyboard shortcuts |
| `editor.inlineSuggest.enabled: false` | No AI "ghost text" as you type. This one is about learning, not clutter |

To undo any of it, delete the line.

## Where RStudio things went

| In RStudio | In Positron |
|---|---|
| Files pane | Explorer icon |
| Environment pane | Variables, right side |
| Git pane | Source Control icon |
| Find in Files | Search icon |
| Menu item you can't find | Command Palette, then type what you want to do |

Sources: Positron's [layout guide](https://positron.posit.co/layout.html) and [RStudio migration guide](https://positron.posit.co/migrate-rstudio.html). Setting names checked against Positron 2026.12.0.
