# Coding standards

Clean layered design, KISS, Single Responsibility, standard practice.
Clean separation between layers and responsibilities is the biggest concern.
Prefer the simpler option when in doubt.

## Language
- Plain, simple language everywhere: code names and comments, docs, commit and PR text.
- Short sentences and everyday words; say what something means for the user. No jargon or dense shorthand where a plain word works.
- UI texts read as if a person wrote them: short, natural, and they may say "you". Don't over-explain; users explore.

## Architecture
- `core`, `folders`, `files`, `text_editing` and the type and tool packages are pure Dart with no UI; `text_editing` is the text editing kit, shared only by types whose files are text (the open text file's owner, the editor kit, the editing page model); a type may have pure helper packages beside it (`markdown_images` for the pictures documents show, `calendar_alerts` for what rings when); each tool's add page is a Flutter package of its own beside it (`syncthing_ui`, `local_folder_ui`); `file_page` is the Flutter contract between the file page and a type's editor (the type with its editor, its view, what the page gives it); `document_editor` is the Flutter package that edits text, `calendar_editor` the one that shows and edits calendars, `image_view` the one that shows pictures and adds them; `images` is the pure-Dart kit that makes a picture ready to keep (its kind, location data out, made smaller) and reads what its header and EXIF data tell; `common_ui` is the Flutter package of UI parts with no app logic, for use across the app (the masonry grid, the page width); `app` holds screens, view models, providers as wiring, platform code and the wiring of tools and types, and uses only the packages' public interfaces.
- Direction: `app` → `document_editor`, `calendar_editor`, `image_view` → `file_page` and the type packages → `text_editing` → `files` → `folders` → `core`; a package only imports the ones below it.
- Each sync tool's conventions live in a pure-Dart package of their own under `plugins/` (`syncthing`, `local_folder`); `core` never knows one, and in the app only the sync-tool wiring imports it.
- Each file type's whole pure side (reading, editing, writing, what cards and search show of it, how a new file looks, whether it merges) lives in a pure-Dart package of its own under `types/` (`markdown`, `plain_text`, `calendar`, `image_file`), on top of `files` (a text type also on `text_editing`); its Flutter editor beside it adds how a file of it opens; `core`, `files` and `text_editing` never know one, and the app only lists them.
- Lower layers never know upper ones; they receive what they need from above.
- Each concern lives in the layer that owns it; app-wide concerns stay in the app.
- App follows MVVM (Flutter's official architecture guide): widgets render state and forward events; controllers / view models own UI flows; services and repositories do the I/O. Riverpod is thin glue, no codegen: a provider creates, hands in and disposes; nothing below a provider holds a `Ref`. Feature folders.
- One wiring point picks implementations; implementation-specific wiring lives in its own file.
- Platforms are told apart only in `app/lib/platform/platform_wiring.dart`; platform-specific code lives in `platform/<os>/` (e.g. `linux/`, `android/`), and everything else gets platform facts injected.
- App-private storage (settings, drafts, backups) is never synced, so it never follows a sync tool's rules (temp names, ignored files).

## Interfaces
- Information hiding: an interface states the question, not how one implementation answers it. A generic layer (core, folders, files, file_page) holds no concept that only some file types or features have: if other implementations would answer "none" or throw, it belongs to the type, and the generic layer offers at most a content-neutral seam. Neutral names don't make a concept neutral.
- Encapsulate what varies: decisions that differ per sync tool or platform stay behind the interface; platform facts are injected into implementations at the wiring point.
- Sync-tool neutral: generic code works unchanged for any sync tool, including one without files on disk.
- One type, one meaning; prefer opaque ids and values over raw paths or mixed data.
- Pure units: a unit knows only its own job; mappings and policies have exactly one owner.
- Validate at the edge, with parse-only constructors.
- Owners: each domain's state has one owner. Events reach it from any source at any time, without waiting; it handles them in order, one at a time, and decides its new state. Its inputs, outputs and state are public in one small contract (sealed types); how it handles them stays internal.

## Code style
- Best design first: model the domain with the right entities and abstractions, then code it; never a quick version, or one shaped after old code, to clean up later.
- Declarative over procedural: say what a value is (collection literals and comprehensions, `map`/`where`/`fold`, `switch` expressions with patterns, `package:collection` helpers), not how to build it step by step. No index loops, counters or flags where a declarative form reads as well.
- Functional where possible: pure functions and immutable values.
- Object-oriented where state or identity is real: an entity owns its data and the rules on it; closed sets of cases are sealed classes, matched exhaustively.
- Mutation only where it is the job (a session, an editor bridge), inside one owner. A loop with local state only where it is the clearest form (e.g. a single-pass parser).
- One rule, one place: logic two operations share is one helper, never two variants.
- Names in the domain's words; doc comments state the contract, not the steps.
- Best behavior, not legacy: existing behavior is no standard to keep. When a better or more correct behavior exists (for users, for the code, for efficiency), propose it with its user-visible impact and switch to it once agreed; compare with old code only to find the differences, never to copy its quirks.

## Robustness
- Restructure, never bolt on: when something doesn't fit (a new requirement, an abstraction of our own or a library's that only allows a shortcut), change or improve the design in the same change, even if that makes it larger. No dirty fixes, workarounds or caches to hide a design problem. Name the restructure in the plan, so its size is agreed up front. Structure and design stay healthy with every change.
- Expected failures are result values; exceptions are only for bugs.
- Never lose user data: if a save can't land, keep the content (e.g. as a conflict copy).
- Never silently recreate deleted files or folders. Accepted exceptions are listed in `docs/known-limitations.md`.
- No automatic writes into synced folders; only user actions write there, so devices can't ping-pong. Finishing a user's own write later is allowed (pending edits written at the next start, the same bytes rewritten once so the sync tool sees them): it is never caused by a remote change.
- Block-exact edits: blocks the user didn't touch keep their bytes; an edited block is rewritten in its own style where possible; never reprint the whole file.
- Edits say what, one writer says how: an edit states the new structure (text, kind, checked, level, position) and never builds file text; one writer per file format turns the doc tree into text, keeping each block's own style. New editing features (headings, quotes, tables) follow the same shape.
- Concurrency: reads that follow a write must see that write.

## Performance and memory
- Work grows with the change, not with the data, where the data can grow (a file's text, a folder's files): handle only what changed, and say what changed, so no receiver has to find it by comparing whole values. A full pass only where the result needs the whole (a save) or its cost was agreed.
- Compute once, when asked: derive each answer once per input, in the entity that owns the input (e.g. a parsed tree per file version), and look it up there; hold no second copy of data for convenience, ask its owner. Needless work counts even when it is fast: before computing an answer, ask who already holds it (an open editor, the listing); re-reading, re-parsing or re-encoding what is already in memory needs a reason.
- No quadratic work (e.g. a copy or full walk per item).

## Quality
- Library first, always: before writing code for a general problem (a file format, metadata, units, dates, text, encoding, math), search for a widely used, trusted, maintained library (or the framework's own, or a dependency already in use) and use it. Check this unasked, at the start of the work, and name what was checked in the plan. Own code only where none fits these rules; the code says which library was checked and why it doesn't fit.
- Only well-trusted dependencies, pinned where normal (actions by commit SHA, SDKs by version, packages via lock files, wrappers by hash). Report where pinning isn't possible.
- A dependency version is at least 2 days old. One less than 7 days old is checked by hand first: the published package matches its source tag, no new dependencies, no new file, network, process or native access, the commit authors are the known ones and the publisher is unchanged.
- Small files and units; split when a unit does two jobs.
- Every change ships with new or updated tests; every bug fix gets a test that fails without it.
- CI stays green; never skip or disable a test.
- Unit tests for every pure package and the view models; UI tests for user flows.
- Hot paths (per keystroke, per listing) get speed tests at sizes well past normal use, against a stated budget with a margin so CI stays green.
- Changes that affect how the UI looks (layout, theme, visuals; not animations or behavior) are also checked with a few screenshots, at least locally (e.g. a UI test on Linux saving the view's layer as PNG), on desktop and touch looks and at a larger text size where it matters.
- Generic code is tested in its own package against fakes (e.g. a fake sync tool); each implementation tests the same flows on its real code.
- Shared test doubles live in the test-only packages (`test_support`; `editor_test_support` for Flutter helpers), never in a production `lib`.
- Structural refactors change no behavior unless a better one is agreed (see Best behavior): the existing tests are the guard and keep their checks; move files with `git mv` instead of rewriting them.
- Adversarial self-review of the diff before asking for review.
