# Initial localization overlay

The catalog contains the first reviewed translation of main menu and startup text. It is incomplete, and is **not a flashing release**.

It is pinned to the original 2026121801 package. Original file and line SHA-256 checks prevent it from being applied to mismatched revisions. Device choices, control flow, Windows code page, and CRLF line endings are preserved. The original creator's handle remains in Chinese by design.

The supplied Python 3.10+ helper is for maintainers; it only copies and edits text and never executes the toolbox. The target folder must not exist. It should be outside the original extracted toolbox.

```text
python localization/apply.py "<original extracted folder>" "<new localized folder>"
```

The new folder is an incomplete localization for review only. A full-scope translation and safe Windows VM validation are still required.
