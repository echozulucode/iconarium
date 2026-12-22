---
type: overview
status: active
updated: 2026-12-21
---

# Find the drawing. Take the part you need.

Iconarium is a free Windows app for people who keep a lot of SVG files. Point it at a folder of icons or diagrams, search by name or by the words inside the drawings, and copy out the whole picture or just one region.

[Download the latest release](https://github.com/echozulucode/iconarium/releases/latest) · [See how it is built](architecture.md)

![The Iconarium gallery showing a grid of icon previews with their file names and folders](screenshots/gallery-light.png)

*Screenshots on this page show the Iconarium interface with generated sample drawings.*

## Browse the folders you already have

Open a folder and start looking. Previews fill in as Iconarium works through the files, with the ones on screen first. There is nothing to import, and your SVGs stay where they are.

Iconarium remembers each library. When you come back, it shows the saved view straight away and checks for changes in the background. If files change while it is open, the gallery updates.

## Search inside the drawings

A diagram called `data-flow-rev-d.svg` may be the one that shows your motor controller. Iconarium reads the titles, descriptions and labels in each SVG, so you can search for what the drawing says and see why each result matched.

![Search results for "motor controller", with the matching label shown under each diagram](screenshots/search-content-light.png)

Start with plain words, then narrow down when you need to:

| Type this | To find |
|---|---|
| `ethernet switch` | Drawings that match both words |
| `"motor controller"` | The exact phrase |
| `valve -legacy` | Valves, leaving out anything marked legacy |
| `network/*switch*.svg` | Files that match a path pattern |

## Take only the part you need

Open a drawing, press `S` and drag a box around one area. Copy or save it as an SVG or a PNG, or drag it out as an SVG file. Backgrounds stay transparent unless you choose a white one when copying a PNG. In an SVG copy, text stays text.

![A region selected in a diagram, with a menu offering copy and save as SVG or PNG](screenshots/viewer-region-menu-light.png)

An SVG region still carries the rest of the drawing, hidden from view. Use PNG if the other parts are confidential.

Want the whole drawing? Select it in the gallery and press Ctrl+C. With several selected, Ctrl+C copies the files together with their paths, and dragging hands over the files. Your originals are never moved.

## Use it from a terminal or an AI assistant

The installer also adds `iconarium-cli`, which searches every library you have opened in the app:

```powershell
iconarium-cli search "load balancer"
```

It can also run as an MCP server, so a compatible AI assistant can search your icons, look at a sheet of candidates and suggest one. Through that server, the assistant cannot export files or change tags unless you allow it. The [setup guide](mcp.md) covers Claude Desktop, Claude Code and VS Code.

## Built for large folders

The search engine has been tested with 50,000 generated icons. In that test, on a Linux virtual machine, 95% of searches of each kind finished in under 7 ms. That measures the engine alone; the full app on your PC will differ. The [performance page](performance.md) has the method and the results that missed their targets.

## Before you install

- **Early release.** The download is version 0.1.0. Version 0.1.1 is in the source code and has not been released.
- **Test your paste and drag.** Iconarium offers SVG and PNG for copying and dragging, but results in Office, Visio and draw.io have not been validated.
- **Expect a Windows warning.** The installer is not Authenticode-signed. Windows SmartScreen will ask you to confirm the first time.
- **Windows only.** There is no macOS or Linux download.
- **Some files have no preview.** Very large or complex SVGs are listed but not drawn. Diagrams with a lot of text take longer to appear.

Iconarium installs for your user account, needs no administrator rights and works offline. It does not upload your drawings. It checks for updates when it starts, and you choose when to download one. It is open source under the [MIT license](../LICENSE).

[Download Iconarium](https://github.com/echozulucode/iconarium/releases/latest), open a folder you know well, and search for a word you remember from one of the drawings.
