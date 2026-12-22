---
type: reference
status: active
updated: 2026-12-21
---

# Iconarium architecture

This page describes how Iconarium 0.1.1 is built: its parts, how data moves between them, and the decisions that shaped it. Version 0.1.1 is the current source and is not released yet; the latest published release is [v0.1.0](https://github.com/echozulucode/iconarium/releases/tag/v0.1.0).

In short, one headless Rust engine does the work. A desktop app and a command-line tool build on it and share one local index. SVG files stay in the folder you chose.

The diagrams follow the [C4 model](https://c4model.com/): context first, then the running parts, then the components inside them. Each image links to its full-size version.

## System context

Iconarium runs on one person's computer. It works with their folders and the Windows desktop, and with an MCP client such as Claude Desktop if they connect one. GitHub Releases is the only service the app contacts.

[![System context diagram: a library user and an MCP client use Iconarium, which reads SVG folders, uses the Windows desktop and checks GitHub Releases](architecture/system-context.svg)](architecture/system-context.svg)

## Containers

In C4, a container is something that runs or stores data. Iconarium has two programs, the desktop app and `iconarium-cli`. They are separate processes that never call each other. They meet only at the files on disk.

[![Container diagram: the user interface, desktop shell, iconarium-cli, library index and thumbnail cache, with their connections](architecture/containers.svg)](architecture/containers.svg)

| Container | Responsibility | Source |
|---|---|---|
| User interface | Shows the gallery, search, viewer and region selection. It does not walk folders or parse SVG files | [`src/`](../src) |
| Desktop shell | Opens and watches libraries, runs background work, writes the index and talks to Windows | [`src-tauri/src/lib.rs`](../src-tauri/src/lib.rs) |
| iconarium-cli | Runs terminal commands, writes JSON for scripts, and works as an MCP server | [`crates/iconarium-cli/src/main.rs`](../crates/iconarium-cli/src/main.rs) |
| Library index | Holds facts about the files, their extracted text, and the app's settings | [`migrations.rs`](../crates/svg-core/src/index/migrations.rs) |
| Thumbnail cache | Holds rendered previews as PNG files | [`paths.rs`](../crates/svg-core/src/paths.rs) |

Two Rust libraries are compiled into these programs:

- **[svg-core](../crates/svg-core/src/lib.rs)** is the engine. Both programs use it, so a file is treated the same way in each. It has no Tauri dependency.
- **[iconarium-catalog](../crates/iconarium-catalog/src/lib.rs)** adds search across libraries, tags, contact sheets and export. Only the command-line tool uses it.

This is why some features differ. The app searches the one library it has open, while the command-line tool searches every library that has been opened in the app. The app also does not read [`iconarium.yaml`](library-metadata.md) yet.

## Components

### Desktop shell

The user interface calls 15 commands, listens for three kinds of event, and loads pictures through two private address schemes. Behind these, a priority queue and a pool of workers keep slow work away from the interface. To stay readable, the diagram shows file reads for the command handlers only; the image protocols and workers read original files too.

[![Component diagram of the desktop shell: commands, image protocols, library lifecycle, file watcher, events, work queue, workers, clipboard and plugins](architecture/desktop-shell-components.svg)](architecture/desktop-shell-components.svg)

### svg-core

The desktop shell uses every part of the engine. The command-line tool uses the index, search and rendering parts, through `iconarium-catalog`.

[![Component diagram of svg-core: scanner, index store, search catalog, SVG analysis, renderer, region crop and viewer preparation](architecture/svg-core-components.svg)](architecture/svg-core-components.svg)

## Deployment

Everything a user needs runs on their own computer. Program files, app data and drawings are kept in three separate places.

[![Deployment diagram: programs in the install folder, index and thumbnails in the app data folder, drawings in user folders, releases on GitHub](architecture/deployment.svg)](architecture/deployment.svg)

### Data on disk

| Data | Windows location | Written by |
|---|---|---|
| SVG library | Any folder you open | You and your other tools |
| `iconarium.yaml` (optional) | Root of the library | People, or `iconarium-cli` when asked to tag |
| Index | `%LOCALAPPDATA%\com.echozed.iconarium\library-index.sqlite3` | The desktop app |
| Thumbnail cache | `%LOCALAPPDATA%\com.echozed.iconarium\thumbnails` | The desktop app |
| Logs | `%LOCALAPPDATA%\com.echozed.iconarium\logs` | The desktop app; the MCP server uses a `cli` subfolder |

The index holds libraries, files, SVG metadata, extracted text, thumbnail records and settings ([schema](../crates/svg-core/src/index/migrations.rs)). It includes text from your drawings and is not encrypted.

What happens at startup depends on why the index can't be opened ([`lib.rs`](../src-tauri/src/lib.rs)):

| Problem | What the app does |
|---|---|
| A newer version of Iconarium made the index | Leaves the index unchanged, asks you to install the latest version, and closes |
| The index is damaged | Moves it aside as a backup and starts a new one. Facts about files are rebuilt when you open the folder again; settings and the list of recent folders start over |
| Anything else, such as another program locking the file | Leaves the index unchanged, shows the reason, and closes |

If the last library's folder is missing or can't be read, the app names the folder and offers Retry or another folder. The library stays in the index.

## Main data flows

### Opening a library

1. The app loads the cached catalog for that folder from SQLite, so a known library appears before the disk is checked.
2. A background scan walks the folder and reports SVG files in batches. It reads names, sizes and dates, not file contents.
3. New and changed files are added to the index and queued for analysis. Files that are gone are removed only after a complete scan, so an interrupted scan does not empty the index.
4. When the scan ends, a watcher picks up later changes. Changes are grouped for 500 ms, and a burst of more than 200 paths triggers one full comparison instead of many small updates.

Each opened library gets a number. Work that finishes late for a library you have already left carries the old number and is ignored.

Source: [`app/library.rs`](../src-tauri/src/app/library.rs), [`library/scanner.rs`](../crates/svg-core/src/library/scanner.rs), [`app/watch.rs`](../src-tauri/src/app/watch.rs).

### Analyzing files and showing thumbnails

A pool of worker threads reads each file, checks it against the limits, and extracts its dimensions and text. The same pool renders thumbnails. Work is taken in this order:

1. Files visible on screen, newest request first
2. Files just outside the view
3. Current search results and files that changed
4. Analysis of the rest of the library
5. Thumbnails for the rest of the library

Analysis comes before background thumbnails so that searching inside files becomes complete sooner. One writer thread saves results to SQLite in batches, and drops a result if the file changed while it was being analyzed.

Source: [`preview/queue.rs`](../src-tauri/src/preview/queue.rs), [`preview/worker.rs`](../src-tauri/src/preview/worker.rs), [`preview/protocol.rs`](../src-tauri/src/preview/protocol.rs).

### Searching

Search runs over an in-memory catalog, not over SQLite. A query can combine words, quoted phrases, exclusions, path patterns and regular expressions. Filename matches rank first, followed by path, title, visible text, description, and IDs or classes.

Source: [`search/query.rs`](../crates/svg-core/src/search/query.rs), [`search/ranking.rs`](../crates/svg-core/src/search/ranking.rs), [`search/catalog.rs`](../crates/svg-core/src/search/catalog.rs).

### Copying or dragging a region

The interface records a selection in the drawing's own units, so zooming and panning do not change it. To copy, it sends only the file ID and the rectangle. The shell then reads the original file again.

[![Dynamic diagram: the seven steps from pressing Ctrl+C on a region to writing SVG and PNG formats to the clipboard](architecture/region-copy.svg)](architecture/region-copy.svg)

The engine wraps the original content in a clip and moves it, giving the crop a canvas that starts at `0,0`. The content is not rewritten, so text stays text. If the PNG cannot be rendered, the SVG is still copied. Saving and dragging use the same crop, written to a file.

How Office, Visio and draw.io handle the clipboard formats has [not been validated yet](windows-validation.md).

Source: [`svg/crop.rs`](../crates/svg-core/src/svg/crop.rs), [`native/clipboard.rs`](../src-tauri/src/native/clipboard.rs), [`native/drag.rs`](../src-tauri/src/native/drag.rs).

### Searching from a terminal or an AI client

`iconarium-cli` opens the app's index in query-only mode and loads every library in it. It never creates or migrates the index. While it runs as an MCP server, it checks for changes in the background as it is used, at most every two seconds.

Six MCP tools are read-only. Two more, for exporting icons and editing tags, appear only when enabled with a command-line flag. See the [CLI and MCP reference](mcp.md).

Source: [`index/database.rs`](../crates/svg-core/src/index/database.rs), [`catalog/reader.rs`](../crates/iconarium-catalog/src/reader.rs), [`cli/mcp.rs`](../crates/iconarium-cli/src/mcp.rs).

## Key decisions

| Decision | Reason | Alternative set aside | Cost |
|---|---|---|---|
| Keep the engine free of Tauri ([`svg-core`](../crates/svg-core/src/lib.rs)) | It can be tested and measured without a window, and the command-line tool reuses it | None recorded | The shell has to pass every operation through a command or event |
| Search in memory, store in SQLite ([`catalog.rs`](../crates/svg-core/src/search/catalog.rs)) | Partial words, paths and regular expressions all work on the same text | SQLite full-text search, whose word splitting suits paths and IDs poorly | The open library's searchable text is held in memory |
| Refuse files above fixed limits ([`config.rs`](../crates/svg-core/src/config.rs)) | In testing, extreme files crashed the process or took many seconds to draw | Catching the failure afterwards, which is not possible for a stack overflow | Files over a limit are listed and found by name, but have no preview. For some limits, the text inside is not searchable |
| Load linked images only from the SVG's own folder ([`renderer.rs`](../crates/svg-core/src/svg/renderer.rs)) | A thumbnail must not reach network shares or unrelated files | The rendering library's default, which opens any path | Images linked from elsewhere, and linked SVG files, are missing from thumbnails |
| Display SVGs as images ([`SvgViewer.tsx`](../src/viewer/SvgViewer.tsx)) | Scripts inside an SVG do not run | None recorded | The viewer cannot highlight or select single shapes |
| Wrap the original content when cropping ([`crop.rs`](../crates/svg-core/src/svg/crop.rs)) | Text, gradients and definitions survive | Writing the drawing out again, which turns text into outlines | The crop file still contains the whole drawing, hidden by the clip |
| Let tools query the app's index ([`database.rs`](../crates/svg-core/src/index/database.rs)) | Tools work whether or not the app is running, and cannot change its data | A server inside the app, or a separate index for tools | Only the library open in the app is kept fully up to date |
| Write all clipboard formats in one session ([`clipboard.rs`](../src-tauri/src/native/clipboard.rs)) | Reopening the clipboard for a second format erased the first ones | The cross-platform clipboard library, still used outside Windows | Windows and Linux run different code, so Linux tests do not cover the Windows path |

A cropped SVG therefore still carries content from outside the selection. Use a PNG copy when that content must not be shared.

## Build and release

Pushing a version tag starts a GitHub Actions job on Windows. It repeats the lint checks and tests, builds a per-user NSIS installer that includes `iconarium-cli`, signs it for the updater, and creates a draft release. Someone then publishes the draft by hand.

The app checks for a new version when it starts and verifies downloads against a public key built into it. The installer itself is not Authenticode-signed, so Windows SmartScreen warns on first run.

Source: [`release.yml`](../.github/workflows/release.yml), [`tauri.conf.json`](../src-tauri/tauri.conf.json), [`tauri.bundle.conf.json`](../src-tauri/tauri.bundle.conf.json).

## Quality and evidence

| Area | What supports it |
|---|---|
| Search, index, cropping and limits | Automated tests in `svg-core`, run on Windows for every pull request |
| Command-line tool and MCP server | Automated tests, including full client sessions |
| Whole app | [End-to-end tests](../scripts/e2e/README.md) on Linux only |
| Clipboard, drag and installer on Windows | No automated tests. The [manual checklist](windows-validation.md) covers the clipboard and drag, and has no recorded results |
| Speed | [Measurements](performance.md) of the engine on a Linux virtual machine, not of the full app on Windows |

## Known limits

- Pasting and dragging into Office, Visio and draw.io has not been validated.
- Thumbnails and region copies of text-heavy diagrams miss their [speed targets](performance.md).
- A crop is misplaced when the outermost `<svg>` element has a `transform`.
- Accented characters stored in different Unicode forms do not match each other in search.

The [issue log](issues.yaml) has the full list.

## Updating the diagrams

The sources are the `.puml` files in [`docs/architecture`](architecture). They use C4-PlantUML 2.9.0 from the standard library in PlantUML 1.2024.3. Rendering needs Java and Graphviz:

```powershell
java -jar plantuml.jar -tsvg docs/architecture/*.puml
```
