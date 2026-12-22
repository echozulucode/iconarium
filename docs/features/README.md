# Feature files

These Gherkin files describe what a person can do with Iconarium and what they see. They cover version 0.1.1, which has not been released yet.

**These files are not run as tests.** The project has no Gherkin runner and no step definitions. A scenario here is a description, not proof that the behavior works. The automated tests are in `crates/*/tests`, `src/**/*.test.ts` and [`scripts/e2e`](../../scripts/e2e/README.md).

## Tags

| Tag | Meaning |
|---|---|
| `@desktop` | Applies to the desktop app |
| `@cli` | Applies to `iconarium-cli` |
| `@mcp` | Applies to the MCP server |
| `@windows` | Needs Windows |
| `@security` | Protects the user from harmful files or unwanted access |
| `@unvalidated` | No automated test or recorded check shows this result on Windows. Tests may cover part of the logic |
| `@known-issue` | The intended behavior, which the current version does not deliver |
| `@issue-N` | Related entry in the [issue log](../issues.yaml) |

A scenario without `@unvalidated` has at least one related automated test. That test may cover only part of the scenario.

## Features

| Feature | Scenarios |
|---|---|
| [Connecting an AI assistant](connecting_an_ai_assistant.feature) | 6 |
| [Copying and dragging drawings](copying_and_dragging_drawings.feature) | 6 |
| [Describing a library with metadata](describing_a_library_with_metadata.feature) | 4 |
| [Finding icons from the command line](finding_icons_from_the_command_line.feature) | 7 |
| [Handling linked images safely](handling_linked_images_safely.feature) | 3 |
| [Handling problem files](handling_problem_files.feature) | 8 |
| [Keeping a library up to date](keeping_a_library_up_to_date.feature) | 5 |
| [Opening a library](opening_a_library.feature) | 9 |
| [Protecting the library index](protecting_the_library_index.feature) | 3 |
| [Reusing a region](reusing_a_region.feature) | 7 |
| [Searching by name and path](searching_by_name_and_path.feature) | 7 |
| [Searching inside drawings](searching_inside_drawings.feature) | 5 |
| [Selecting a region](selecting_a_region.feature) | 5 |
| [Selecting drawings](selecting_drawings.feature) | 5 |
| [Updating the app](updating_the_app.feature) | 4 |
| [Using drawings in Office and diagram editors](using_drawings_in_office_and_diagram_editors.feature) | 5 |
| [Viewing a drawing](viewing_a_drawing.feature) | 5 |

## Writing scenarios

- Describe what the user wants and sees, not the controls they use.
- Keep one action and its result in each scenario.
- Leave sizes, timings and limits to the code and its tests.
- Leave out planned features until they are built.
- Remove `@unvalidated` when a test or a recorded result in the [Windows checklist](../windows-validation.md) covers the scenario.
