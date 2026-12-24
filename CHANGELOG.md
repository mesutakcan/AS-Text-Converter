# Changelog

## v1.3 (24/12/2026)

- Button icons are embedded in the compiled executable; the `icons` folder is only needed when running the script.
- A warning is shown when alphabet files are missing, cannot be read, or contain no rules.
- New shortcuts: Ctrl+O (open), Ctrl+S (save), Ctrl+L (clear input), Ctrl+Shift+C (copy result).
- `.txt` is added when a file is saved without an extension.
- The punctuation option is now labeled "Remove punctuation and symbols".
- Fixed: punctuation cleanup removed non-breaking spaces and joined words.
- Fixed: files without a BOM that contain zero bytes opened as empty text; a warning is now shown.

## v1.2 (23/12/2026)

- New "Remove non-ASCII characters" option, applied after character replacement.
- New Settings menu for automatic copying, selection of pasted text, and always-on-top, replacing the Settings group in the window.
- F1 opens About while the program window is active.
- Circumflexed letters added to the Turkish table.
- Fixed: ANSI and UTF-16 BE text files opened as unreadable text.
- Fixed: removing or replacing emoji and other non-BMP characters could damage other characters.
- Fixed: decomposed (NFD) text did not match character rules.
- Fixed: Open and Save dialogs could open behind the window when it was always on top.
- A warning is shown when settings cannot be saved.

## v1.1 (22/12/2026)

- Main menu with File, Edit, View, and Help actions, including About.
- Menu items that follow the enabled state of their corresponding text buttons.

## v1.0 (22/12/2026)

- Initial release.
