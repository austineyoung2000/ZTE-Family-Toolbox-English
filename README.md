# ZTE Family Toolbox — English localization

Private, display-text localization of **中兴家族工具箱 (ZTE Family Toolbox)**, test version **2026121801**.

**Original creator:** Coolapk@某贼 (Mouzei), XDA@SYXZ.  
**Original notice:** Free forever, not for sale.  
All development credit belongs to the original authors and respective third-party contributors. No original-tool authorship or localization credit is claimed here.

## English coverage

- Startup, main menu, submenus, confirmation prompts, warnings and status messages.
- Flashing, partition, backup, recovery, device detection, slot, image and diagnostic messages.
- Model and region display labels, tools' text documentation, device-resource provenance notes.
- 51 translated files, including 2,189 line-level edits and seven document replacements.
- All 248 original files are accounted for; the other 197 files remain byte-identical.

The toolbox is **Windows-only**. Original filenames and internal paths, flashing commands, tool arguments, model identifiers, partition identifiers, drivers, binaries, and device programmer files are preserved. Compiled third-party utilities and five original illustrated guides remain untouched; their embedded Chinese language content has not been fully localized.

## Build an English copy offline

This repository contains the entire reviewed translation overlay, not a redistributed copy of the original toolbox binaries. Obtain the exact original test archive from its author, extract it, and install Python 3.10+.

From this repository folder:

```powershell
python localization/apply.py "C:\\path\\to\\original-toolbox" "C:\\path\\to\\english-toolbox"
```

The second directory must not already exist. The helper checks the source hashes of all 248 files, applies the display-text catalog, and verifies the entire result. It never launches the toolbox or edits the original folder. The launcher in the English copy retains its original filename (`中兴家族工具箱.bat`) to avoid breaking internal references.

- [Localization instructions](localization/README.md)
- [Static verification and limitations](docs/localization-audit.md)
- [Primary menu reference](docs/main-menu.md)
- [Original author and third-party credits](CREDITS.md)

## Safety and permission

Static localization checks passed, but real Windows runtime behavior and flashing have not been tested. Do not use this localized copy on a real phone until it has undergone independent Windows VM testing and operation-specific verification. The original tool includes a legacy EDL option marked unmaintained for some models.

The original package states that it is free forever and resale is prohibited. A general permission to redistribute the modified full bundle was not found. Keep this repository private. No bundled executable, firmware or original archive is included. Preserve original notices and obtain permission before redistributing the full bundle.
