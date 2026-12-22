---
type: reference
status: active
updated: 2026-12-21
---

# Iconarium architecture

This page describes how Iconarium 0.1.1 is built: its parts, how data moves between them, and the decisions that shaped it. Version 0.1.1 is the current source and is not released yet; the latest published release is [v0.1.0](https://github.com/echozulucode/iconarium/releases/tag/v0.1.0).

In short, one headless Rust engine does the work. A desktop app and a command-line tool sit on top of it and share one local index. SVG files stay in the folder you chose.

## System overview

```mermaid
flowchart TB
    user(["Person"])
    client(["Terminal, script or MCP client"])

    subgraph desktop["Desktop app"]
        ui["React UI<br/>gallery, search, viewer, region selection"]
        shell["Tauri shell (src-tauri)<br/>commands, work queue, file watcher, clipboard, drag"]
    end

    subgraph tools["Command-line tool"]
        cli["iconarium-cli<br/>commands and MCP server"]
        catalog["iconarium-catalog<br/>multi-library search, tags, previews, export"]
    end

    core["svg-core<br/>discovery, index, search, analysis, rendering, crop"]

    subgraph local["Local disk"]
        library[("SVG library folder<br/>optional iconarium.yaml")]
        index[("SQLite index")]
        thumbs[("Thumbnail cache")]
    end

    windows["Windows clipboard, drag and drop, File Explorer"]
    releases["GitHub Releases"]

    user --> ui
    client -->|"arguments or MCP over stdio"| cli
    ui <-->|"IPC commands, events, image protocols"| shell
    shell --> core
    cli --> catalog
    catalog --> core
    core -->|"reads SVGs"| library
    core <-->|"app reads and writes, tool only queries"| index
    shell <--> thumbs
    catalog -->|"reads metadata, writes tags on request"| library
    shell --> windows
    shell -->|"update check and download"| releases
```

Arrows show which part starts an interaction or which way data moves. The app and the command-line tool are separate processes; they meet only at the files on disk.

## Parts

| Part | Responsibility | Source |
|---|---|---|
| React UI | Shows the virtualized gallery, search, viewer and region selection. It does not walk folders or parse SVG files | [`src/`](../src) |
| Tauri shell | Owns app state, the priority work queue, the file watcher, the clipboard and drag-out. Exposes 15 commands and two image protocols to the UI | [`src-tauri/src/lib.rs`](../src-tauri/src/lib.rs) |
| svg-core | The headless engine: discovery, index, search, SVG analysis, rendering and cropping. It has no Tauri dependency | [`crates/svg-core/src/lib.rs`](../crates/svg-core/src/lib.rs) |
| iconarium-catalog | The read side of the index for tools: search across libraries, tags, contact sheets, export and `iconarium.yaml` | [`crates/iconarium-catalog/src/lib.rs`](../crates/iconarium-catalog/src/lib.rs) |
| iconarium-cli | Terminal commands, JSON output for scripts, and an MCP server over stdio | [`crates/iconarium-cli/src/main.rs`](../crates/iconarium-cli/src/main.rs) |

The desktop shell uses `svg-core` directly and does not use `iconarium-catalog`. This is why some features differ: the app searches the one library it has open, while the command-line tool searches every library that has been opened in the app. The app also does not read [`iconarium.yaml`](library-metadata.md) yet.

### Data on disk

| Data | Windows location | Written by |
|---|---|---|
| SVG library | Any folder you open | You and your other tools |
| `iconarium.yaml` (optional) | Root of the library | People, or `iconarium-cli` when asked to tag |
| Index | `%LOCALAPPDATA%\com.echozed.iconarium\library-index.sqlite3` | The desktop app |
| Thumbnail cache | `%LOCALAPPDATA%\com.echozed.iconarium\thumbnails` | The desktop app |

The index holds libraries, files, SVG metadata, extracted text, thumbnail records and settings ([schema](../crates/svg-core/src/index/migrations.rs)). If it cannot be opened at startup, the app moves it aside and builds a new one ([`lib.rs`](../src-tauri/src/lib.rs)).

## Main data flows

### Opening a library

1. The app loads the cached catalog for that folder from SQLite, so a known library appears before the disk is checked.
2. A background scan walks the folder and reports SVG files in batches. It reads names, sizes and dates, not file contents.
3. New and changed files are added to the index and queued for analysis. Files that are gone are removed.
4. When the scan ends, a watcher picks up later changes. Changes are grouped for 500 ms, and a burst of more than 200 paths triggers one full comparison instead of many small updates.

Source: [`app/library.rs`](../src-tauri/src/app/library.rs), [`library/scanner.rs`](../crates/svg-core/src/library/scanner.rs), [`app/watch.rs`](../src-tauri/src/app/watch.rs).

### Analyzing files and showing thumbnails

A pool of worker threads reads each file, checks it against the limits, and extracts its dimensions and text. The same pool renders thumbnails. Work is taken in this order:

1. Files visible on screen, newest request first
2. Files just outside the view
3. Current search results
4. Analysis of the rest of the library
5. Thumbnails for the rest of the library

Analysis comes before background thumbnails so that searching inside files becomes complete sooner. One writer thread saves results to SQLite in batches, and drops a result if the file changed while it was being analyzed.

Source: [`preview/queue.rs`](../src-tauri/src/preview/queue.rs), [`preview/worker.rs`](../src-tauri/src/preview/worker.rs), [`preview/protocol.rs`](../src-tauri/src/preview/protocol.rs).

### Searching

Search runs over an in-memory catalog, not over SQLite. A query can combine words, quoted phrases, exclusions, path patterns and regular expressions. Filename matches rank first, followed by path, title, visible text, description, and IDs or classes.

Source: [`search/query.rs`](../crates/svg-core/src/search/query.rs), [`search/ranking.rs`](../crates/svg-core/src/search/ranking.rs), [`search/catalog.rs`](../crates/svg-core/src/search/catalog.rs).

### Copying or dragging a region

The UI records a selection in SVG units, so zooming and panning do not change it. The engine wraps the original content in a clip and a translation, giving the crop a canvas that starts at `0,0`. The content is not rewritten, so text stays text. The app then places the result on the clipboard in several formats, saves it, or offers it as a file to drag.

How Office, Visio and draw.io handle those formats has [not been validated yet](windows-validation.md).

Source: [`svg/crop.rs`](../crates/svg-core/src/svg/crop.rs), [`native/clipboard.rs`](../src-tauri/src/native/clipboard.rs), [`native/drag.rs`](../src-tauri/src/native/drag.rs).

### Searching from a terminal or an AI client

`iconarium-cli` opens the app's index in query-only mode and loads every library in it. It never creates or migrates the index. While it runs as an MCP server, it checks for changes in the background as it is used, at most every two seconds.

Six MCP tools are read-only. Two more, for exporting icons and editing tags, appear only when enabled with a command-line flag. See the [CLI and MCP reference](mcp.md).

Source: [`index/database.rs`](../crates/svg-core/src/index/database.rs), [`catalog/reader.rs`](../crates/iconarium-catalog/src/reader.rs), [`cli/mcp.rs`](../crates/iconarium-cli/src/mcp.rs).

## Key decisions

| Decision | Reason | Cost |
|---|---|---|
| Keep the engine free of Tauri ([`svg-core`](../crates/svg-core/src/lib.rs)) | It can be tested and measured without a window, and the command-line tool reuses it | The shell has to pass every operation through a command or event |
| Search in memory, store in SQLite ([`catalog.rs`](../crates/svg-core/src/search/catalog.rs)) | Substring, path and regex searches scan the text directly | The open library's searchable text is held in memory |
| Limit file size, node count, nesting depth and text volume ([`config.rs`](../crates/svg-core/src/config.rs)) | In testing, extreme files crashed the process or took minutes to render | Files over a limit are listed but have no preview |
| Load linked images only from the SVG's own folder ([`renderer.rs`](../crates/svg-core/src/svg/renderer.rs)) | A thumbnail must not reach network shares or unrelated files | Images linked from elsewhere, and linked SVG files, are missing from thumbnails |
| Display SVGs as images ([`SvgViewer.tsx`](../src/viewer/SvgViewer.tsx)) | Scripts inside an SVG do not run | The viewer is not interactive |
| Wrap the original content when cropping ([`crop.rs`](../crates/svg-core/src/svg/crop.rs)) | Text, gradients and definitions survive | The crop file still contains the whole drawing, hidden by the clip |
| Share the index read-only with tools ([`database.rs`](../crates/svg-core/src/index/database.rs)) | Tools cannot damage the app's data | Only the library open in the app is kept fully up to date |

A cropped SVG therefore still carries content from outside the selection. Use a PNG copy when that content must not be shared.

## Build and release

Pushing a version tag starts a GitHub Actions job on Windows. It repeats the lint checks and tests, builds a per-user NSIS installer that includes `iconarium-cli`, signs it for the updater, and creates a draft release. Someone then publishes the draft by hand.

The app checks for a new version when it starts and verifies downloads against a public key built into it. The installer itself is not Authenticode-signed, so Windows SmartScreen warns on first run.

Source: [`release.yml`](../.github/workflows/release.yml), [`tauri.conf.json`](../src-tauri/tauri.conf.json), [`tauri.bundle.conf.json`](../src-tauri/tauri.bundle.conf.json).

## Known limits

- Pasting and dragging into Office, Visio and draw.io has not been validated.
- Thumbnails and region copies of text-heavy diagrams miss their [speed targets](performance.md).
- A crop is misplaced when the outermost `<svg>` element has a `transform`.
- Accented characters stored in different Unicode forms do not match each other in search.

The [issue log](issues.yaml) has the full list.
