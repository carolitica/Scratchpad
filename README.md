# Scratchpad

A simple notes app with the look of the original iPhone Notes app: yellow legal-pad paper, a handwriting-style font and glossy tan toolbars.

It's one self-contained `index.html` with no build step and no dependencies apart from the Patrick Hand font from Google Fonts. To run it, open `index.html` in a browser.

## Features

- Notes list: each note's first line as its title, last-edited time, note count, ＋ to add
- Editor on ruled paper, with the date and time at the top and a Done button while typing
- Previous and next note, copy, and delete with a confirm sheet
- Formatting bar: checklists (tap the box to tick), indent and outdent (also Tab and Shift+Tab), strikethrough (also Ctrl/Cmd+Shift+X), and black, red or blue ink. Checklist and indent apply to whole lines; strikethrough and ink apply to the selected text.
- Each note body is stored as a list of lines, `{i: indent, k: checkbox -1/0/1, r: [[text, strike, color]]}`, saved as a JSON string. It's rebuilt into the page with text nodes, so saved data is never inserted as HTML. Older plain-text notes still load.
- Sync across devices: when opened as a Claude artifact while signed in, each note is saved as its own private record under `data/users/<id>` in the artifact database. A note with a newer edit replaces the older copy, and changes appear live on other open devices.
- Offline copy: notes also stay in the browser's `localStorage`. With no Claude sign-in (for example, opening the file directly), the app works on that device only.

The live prototype is published as a private Claude artifact.
