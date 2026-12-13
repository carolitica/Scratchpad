# Scratchpad

A simple notes app with the look of the original iPhone Notes app: yellow legal-pad paper, a handwriting-style font and glossy tan toolbars.

Scratchpad comes in three forms that share one page, `Scratchpad/Web/index.html`:

- **Web:** a Claude artifact (plain HTML, CSS and JavaScript, no build step). Open `Scratchpad/Web/index.html` in a browser to try it.
- **iPhone/iPad and Mac:** a SwiftUI app (`Scratchpad.xcodeproj`, one multiplatform target) that shows the same page in a web view and stores notes in SwiftData, synced through iCloud (CloudKit).

## Building the apps

Requires Xcode 16 or later, iOS 17 or later, and macOS 14 or later.

1. Open `Scratchpad.xcodeproj`. Under the Scratchpad target's **Signing & Capabilities**, choose your team (a paid Apple Developer account is needed for iCloud).
2. If the bundle ID `com.carolitica.scratchpad` or the iCloud container `iCloud.com.carolitica.scratchpad` is taken, change both: the bundle ID in build settings, the container in `Config/Scratchpad-*.entitlements`.
3. Pick an iPhone, the simulator or **My Mac**, then Run.

### How the app and the page talk

- Page → app: `window.webkit.messageHandlers.scratchpad.postMessage({op, …})`, where `op` is `ready`, `set` (id, text, d, t), `delete` (id) or `copy` (text).
- App → page: `window.__scratchpadSnapshot(notes, label)`, sent after `ready` and whenever stored notes change, including changes that arrive from iCloud.

The bundled Patrick Hand font is under the SIL Open Font License (`Scratchpad/Web/PatrickHand-OFL.txt`).

## Features

- Notes list: each note's first line as its title, last-edited time, note count, ＋ to add
- Editor on ruled paper, with the date and time at the top and a Done button while typing
- Previous and next note, copy, and delete with a confirm sheet
- Formatting bar: checklists (tap the box to tick), indent and outdent (also Tab and Shift+Tab), strikethrough (also Ctrl/Cmd+Shift+X), and black, red or blue ink. Checklist and indent apply to whole lines; strikethrough and ink apply to the selected text.
- Each note body is stored as a list of lines, `{i: indent, k: checkbox -1/0/1, r: [[text, strike, color]]}`, saved as a JSON string. It's rebuilt into the page with text nodes, so saved data is never inserted as HTML. Older plain-text notes still load.
- Sync across devices: when opened as a Claude artifact while signed in, each note is saved as its own private record under `data/users/<id>` in the artifact database. A note with a newer edit replaces the older copy, and changes appear live on other open devices.
- Offline copy: notes also stay in the browser's `localStorage`. With no Claude sign-in (for example, opening the file directly), the app works on that device only.

The live prototype is published as a private Claude artifact.
