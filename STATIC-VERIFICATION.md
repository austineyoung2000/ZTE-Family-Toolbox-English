# Localization audit

Source: `中兴家族工具箱-测试版-2026121801.7z`  
Archive SHA-256: `987f7c3b1dd1c7356c4817d1f15e51c1d95e3bc2d4b28d4750e871b4ae9c7180`  
Archive size: 49,289,843 bytes; 248 regular files.

## Static verification — passed

| Check | Result |
|---|---:|
| Source inventory and SHA-256 checks | 248/248 files |
| Output inventory and SHA-256 checks | 248/248 files |
| Files localized | 51 |
| Other files byte-identical | 197 |
| Line-level edits | 2,189 |
| Whole-document replacements | 7 |
| Bundled executables, drivers, images, partition XML, loaders, APKs or firmware run or modified | 0 |

All edited batch lines preserve original encoding and line endings. Changes are limited to reviewed console and log text, presentation-only values and generated human-readable prompts. The patcher checks shell metacharacter and expansion-placeholder sequences, and preserves whitespace/token count in log calls. Each device/region CSV retains its non-display fields, identifiers and column counts. All bytes outside cataloged spans remain intact. An additional scan found no remaining Han characters in the recognized console/log display spans.

The original and English output inventories were verified against exact expected hashes. Source files were never overwritten. The source archive was inspected without executing any software.

## Scope and limitations

- The script interface is localized; comments, original path names, internal identifiers, device codes, partition names and command arguments are not translated. A pre-existing backup-folder helper line contains Chinese text where CMD expects a command; it is deliberately not repaired in this UI-only project.
- Five JPG illustrated guides and the compiled third-party utilities' language resources are unchanged. These are not a fully English rendering of those assets. Do not replace technical screenshots or alter compiled helpers without further review.
- The text mode guide preserves the mode instructions; the hardware-disassembly/test-point passage is summarized conservatively rather than translated into disassembly instructions.
- Translation accuracy has not undergone an independent bilingual review. Console wrapping and rendering at different screen widths remain to be tested.
- The archive's no-resale notice is explicit. No general full-bundle modification/redistribution license was located. The repository contains the localization overlay only and preserves named attribution. Unknown binary provenance and individual license compliance remain to be reviewed.

## Runtime validation still outstanding

The source includes native executables and administrator elevation; its static checks do not establish that it is trusted software. Run initial navigation, confirmations, error paths, and display tests in an isolated disposable Windows VM, with USB passthrough and device access disabled. Compare operation logic using non-destructive test stubs, and review each supported device/firmware combination before any real operation. Never treat this audit as successful live flashing, bootloader unlock/relock, or recovery testing.

The original author marks certain legacy EDL operations unmaintained. Localization does not change that limitation. No runtime or device test has been performed.
