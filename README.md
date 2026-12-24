# AS Text Converter

[![Version](https://img.shields.io/badge/Version-1.3-brightgreen.svg)](https://github.com/mesutakcan/AS-Text-Converter/releases)
[![AutoHotkey](https://img.shields.io/badge/Language-AutoHotkey_v2-green.svg)](https://www.autohotkey.com/)
[![Platform](https://img.shields.io/badge/Platform-Windows-blue.svg)](https://www.microsoft.com/windows)
[![GitHub release](https://img.shields.io/github/v/release/mesutakcan/AS-Text-Converter)](https://github.com/mesutakcan/AS-Text-Converter/releases)
[![GitHub downloads](https://img.shields.io/github/downloads/mesutakcan/AS-Text-Converter/total)](https://github.com/mesutakcan/AS-Text-Converter/releases)
[![License](https://img.shields.io/github/license/mesutakcan/AS-Text-Converter)](https://github.com/mesutakcan/AS-Text-Converter/blob/main/LICENSE)
[![GitHub issues](https://img.shields.io/github/issues/mesutakcan/AS-Text-Converter)](https://github.com/mesutakcan/AS-Text-Converter/issues)
[![GitHub stars](https://img.shields.io/github/stars/mesutakcan/AS-Text-Converter?style=social)](https://github.com/mesutakcan/AS-Text-Converter/stargazers)
[![GitHub forks](https://img.shields.io/github/forks/mesutakcan/AS-Text-Converter?style=social)](https://github.com/mesutakcan/AS-Text-Converter/forks)

[Türkçe](README-TR.md) | [English](README.md)

TextConverter is a Windows desktop utility built with **AutoHotkey v2.0**. It converts and cleans text as you type, with live character, word, and line counts. Use the included language maps or define your own rules to prepare text for search, filenames, data entry, and other everyday tasks.

![Main Interface Screenshot](docs/ss-1.png)

## Features

- **Live preview:** the converted output and character, word, and line counts update as you edit the input.
- **Language-aware transliteration:** replace language-specific letters using editable alphabet files; 19 language maps are included.
- **Locale-aware letter case:** keep the original case or convert to lowercase, uppercase, or title case. With transliteration enabled, invariant casing is used to preserve ASCII output. With transliteration off, the selected map's locale can apply language-specific casing (such as Turkish `i/İ` and `ı/I`, German `ß → SS`, and Greek word-final `σ → ς`).
- **Flexible whitespace handling:** keep spaces, remove horizontal whitespace, replace it with custom text, collapse repeated horizontal whitespace, or merge line breaks into spaces.
- **Custom character rules:** remove selected characters or replace characters one-to-one with paired lists.
- **Cleanup options:** remove ASCII digits, punctuation/symbols, or all non-ASCII characters.
- **Convenient input and output:** open a `.txt` file (ANSI, UTF-8, or UTF-16 with BOM) in the input, paste or copy either text field, save converted text as a UTF-8 `.txt` file, clear the input, or drag text into the input area. Dragging files inserts their names.
- **Adjustable interface:** resize the window and drag the splitters to change the input and output areas.
- **Application menu:** use File, Edit, and View actions such as opening/saving text, clearing/pasting/copying text, and opening or refreshing alphabets. The Settings menu controls automatic copying, selection of pasted text, and always-on-top. The Help menu includes About (F1).
- **System tray menu:** open Text Converter or exit from the tray; the standard AutoHotkey menu items are removed. The tray and application window use `app.ico`.
- **Optional helpers:** automatically copy non-empty results, select pasted text, and keep the window on top.
- **Keyboard shortcuts:** Ctrl+O opens a text file, Ctrl+S saves the converted text, Ctrl+L clears the input, Ctrl+Shift+C copies the result, and F1 opens About.
- **Persistent settings:** conversion options and layout dimensions are saved to `settings.ini` when the application closes.

## Requirements

- Windows
- [AutoHotkey v2.0](https://www.autohotkey.com/) is required only to run the `.ahk` script. The compiled release executables include the runtime.

## Getting Started

### Run a release executable

1. Download `TextConverter_x64.exe` or `TextConverter_x86.exe` from the [GitHub Releases](https://github.com/mesutakcan/AS-Text-Converter/releases) page. Use x64 on 64-bit Windows and x86 on 32-bit Windows.
2. Keep the executable in a writable folder alongside the `alphabets/` directory. If you downloaded only the executable, copy `alphabets/` from the folder containing `TextConverter.ahk` in the release's **Source code (zip)** archive into the same folder as the executable. Icons are built into the executable, and the `.ahk` helper files are not needed. Without alphabet files the app still runs, but language character replacement is unavailable.
3. Double-click the executable to start the application. AutoHotkey does not need to be installed separately. The app saves `settings.ini` beside the executable, so the folder must be writable.

Windows may display a security warning for downloaded executables. Only run the file if it came from the official project release; do not disable Windows security features to run it.

### Run from source

1. Install [AutoHotkey v2.0](https://www.autohotkey.com/).
2. Keep `TextConverter.ahk`, `IconButton.ahk`, `CtrlToolTip.ahk`, `icons/`, and `alphabets/` together in the same folder.
3. Double-click `TextConverter.ahk` to launch the application.
4. Type or paste text into **Original Text**. You can also drag text or files into the input box; dropped files are inserted as filenames.
5. Choose a language and enable or disable the conversion options. The result appears immediately in **Converted Text**.

Use the buttons below the input to clear, open a `.txt` file, copy, or paste text. Files larger than 5 MiB show a warning and require confirmation before loading. Use the copy and save buttons below the output to copy the converted result or save it to a `.txt` file. The input and output panes can be resized with their splitter bars.

## Conversion Order

When multiple options are enabled, TextConverter first converts the input to composed Unicode form (NFC) and then applies the options in this order:

1. Custom character replacement
2. Selected language's character map
3. Custom character removal
4. Number removal
5. Punctuation and symbol removal
6. Non-ASCII character removal
7. Merge line breaks
8. Collapse repeated horizontal whitespace
9. Letter-case conversion
10. Space removal or replacement

This order matters. For example, custom replacements happen before the language map, while case conversion happens after cleanup.

## Included Languages

The `alphabets/` folder (next to `TextConverter.ahk` / the executable) includes mapping files for:

Arabic, Bulgarian, Croatian, Czech, French, German, Greek, Lithuanian, Polish, Portuguese, Romanian, Russian, Serbian (Cyrillic), Serbian (Latin), Slovak, Spanish, Turkish, Ukrainian, Vietnamese

### Adding or Editing Alphabet Files

Click the **folder icon** next to the language dropdown to open `alphabets/`, add or edit a `.txt` file, and click the **refresh icon** to reload the list.

Format:
- Lines starting with `;` or `#` are comments
- Optional locale header for letter case rules: `; locale: tr-TR`
- Mappings use `source=target` (the first `=` is the separator)
- An empty target removes the source character when transliteration is enabled
- Save the file as UTF-8; the filename (without `.txt`) is shown in the language dropdown

Example (`alphabets/Turkish.txt`):

```ini
; Turkish to English (ASCII)
; locale: tr-TR
Ç=C
Ğ=G
İ=I
Ö=O
Ş=S
Ü=U
ç=c
ğ=g
ı=i
ö=o
ş=s
ü=u
Â=A
Î=I
Û=U
â=a
î=i
û=u
```

For custom character replacement, enter the source characters in the first field and their replacements in the second. Replacement is enabled only when both fields contain the same number of characters; each source character is paired with the character in the same position.

## Known Issues

- **Punctuation cleanup also removes symbols and emoji.** It keeps Unicode letters, combining marks, numbers, and whitespace; other characters are removed.
- **Number cleanup only removes ASCII digits (`0–9`).** Numerals from other writing systems are not covered by this option.
- **Dropping files does not import their contents.** It inserts each dropped file's name into the input text.

## Project Structure

- `src/TextConverter.ahk`: main application
- `src/IconButton.ahk`: icon button helper (included dependency)
- `src/CtrlToolTip.ahk`: tooltip helper (included dependency)
- `src/alphabets/`: language mapping `.txt` files
- `src/icons/`: toolbar and button `.ico` assets
- `docs/`: screenshots and documentation assets

## License

This project is licensed under the GNU General Public License v3.0.

## Credits

TextConverter includes these AutoHotkey v2 helper libraries by Mesut Akcan:

- [IconButton](https://github.com/mesutakcan/IconButton) (`IconButton.ahk`): adds icon support to GUI buttons.
- [CtrlToolTip](https://github.com/mesutakcan/CtrlToolTip) (`CtrlToolTip.ahk`): adds standard Windows tooltips to GUI controls.

## Contact

**Author**: Mesut Akcan\
**Email**: <makcan@gmail.com>\
**Blog**: [mesutakcan.blogspot.com](http://mesutakcan.blogspot.com)\
**YouTube**: [youtube.com/mesutakcan](http://youtube.com/mesutakcan)\
**GitHub**: [mesutakcan](http://github.com/mesutakcan)