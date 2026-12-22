---
type: overview
status: active
updated: 2026-12-21
---

# Iconarium: executive overview

**Iconarium is ready for individual trial use on Windows, but not yet for a team rollout that depends on pasting drawings into Office.** It makes large folders of SVG drawings searchable, including by the words inside them. The core engine has been tested with 50,000 files. How its output behaves in PowerPoint, Word, Visio and draw.io has not been validated.

## The problem

Icons and technical diagrams often collect in deep folder trees. A file name may not say what a drawing contains, and when only one part of a diagram is needed, someone has to open an editor and cut it out.

## What it does

- **Finds drawings.** Search covers file names, folders and the text inside each SVG.
- **Shows them quickly.** A folder can be browsed while it is still being indexed, and opens from a saved index next time.
- **Takes out what is needed.** A person can copy, save or drag a whole drawing or a selected region.
- **Serves other tools.** A command-line tool and an MCP server let scripts and AI assistants search the same libraries. The MCP server is read-only unless someone turns on export or tagging.

The files stay in their own folder, and the app works offline. It checks GitHub for updates when it starts.

## Why a trial is reasonable now

- **It is released and costs little to try.** Version 0.1.0 was published on 24 October 2026. It is free under the MIT license and installs for one user without administrator rights.
- **The engine holds up at size.** On a Linux virtual machine with a generated set of 50,000 icons, 95% of searches of each type tested finished in under 7 ms, and a saved library loaded in about 0.14 seconds. These figures cover the engine only, not the full app on Windows. See the [performance results](performance.md).
- **Difficult files are contained.** Tests with deliberately broken and oversized SVGs found three serious faults, and all three were fixed. Files beyond the limits are listed without a preview.

## What should hold back a wider rollout

| Limit | Consequence |
|---|---|
| Paste and drag into Office, Visio and draw.io are not validated | Test your own workflow before relying on it |
| The Windows checklist has no recorded results | Automated checks pass on Windows, but behavior on real desktops is not documented |
| The installer has no Authenticode signature | Windows shows a warning on first run, and some organizations may block it |
| Text-heavy diagrams render more slowly than targeted | Large diagram libraries take longer to fill in |
| A region copied as SVG still contains the whole drawing, hidden | Copy as PNG when the rest must stay private |

## Direction

Version 0.1.1 is in the source code but is not released yet. It updates dependencies and corrects how the MCP server reads library references. The recorded next steps are:

1. Complete the [Windows and Office checklist](windows-validation.md) and record the results.
2. Publish 0.1.1, which will also be the first real test of updating an installed copy.

Two smaller items remain open: indexing a folder without opening the app, and an in-app menu for setting up the MCP server. No dates are set.

## Recommended next step

Try it on one real library with one or two people, and test the exact paste or drag they need. Widen its use only if that works and the unsigned installer is acceptable in your environment.

More detail: [product overview](product-overview.md), [architecture](architecture.md), [open issues](issues.yaml).
