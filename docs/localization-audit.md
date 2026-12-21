# Localization audit

Source: `中兴家族工具箱-测试版-2026121801.7z`  
Archive SHA-256: `987f7c3b1dd1c7356c4817d1f15e51c1d95e3bc2d4b28d4750e871b4ae9c7180`  
Size: 49,289,843 bytes, 248 regular files after extraction.

## Findings

- 52 decoded text files contain Chinese characters, on 2,982 lines. This count includes comments, labels, structured device data, credit names and configuration text, not just individual UI strings.
- The main launcher and most toolbox batches use the GB18030/Windows code page 936-compatible encoding with CRLF newlines.
- Other text resources use UTF-8. File encodings must be retained individually.
- The toolbox includes five JPG images and multiple compiled Windows utilities with their own language resources; these are not localized by a batch-text-only pass.
- Device-specific loaders, partition XML, firmware, boot-chain files and Android utilities are separate from display strings and must remain byte-for-byte unchanged.
- The launcher uses an administrator-elevation helper and delegates operations to additional scripts and executables. The archive is not trusted merely because extraction and static checks succeeded.
- The original archive's no-resale notice is explicit. A general full-toolbox redistribution/modification license was not found in the inspected files.

## Work completed

- Original archive located, extracted with path checks, and inspected without launching bundled executables.
- Attribution inventory and primary menu reference written.
- Initial display-only translation overlay prepared; it refuses unrecognized original file versions and copies to a new directory rather than editing the source.
- Original package is not redistributed in GitHub.

## Remaining work before a full release

1. Finish reviewing and translating every menu, prompt, warning, dialog, log and document. Preserve the original personal names and copyright text.
2. Carefully distinguish user-visible strings from strings consumed by batch commands or by helper tools. Do not translate paths, identifiers, partition labels, tool arguments, or machine-readable values unless proven to be presentation-only.
3. Review image resources and compiled utility language settings. Do not patch signed binaries, device programmers or images blindly.
4. Review missing license/credit data for every bundled dependency and ensure permission for the intended use.
5. Independently review translation accuracy; run launcher tests in a disposable Windows virtual machine with no connected phone, USB passthrough, or firmware-target access.
6. Verify warning text and destructive-operation confirmation gates remain intact, test navigation using non-destructive stubs, and compare operation logic and all binary hashes.
7. Only after validation and authorization, package a completed English release for the appropriate Windows system. The current state is not a release and is not suitable for a live device recovery.

## Initial overlay verification

- The offline helper produced a new copy successfully from the pinned original archive.
- All 248 regular files were present in the output; 246 were byte-identical.
- Exactly 36 cataloged text lines changed across the main launcher and the display version configuration. Original line counts and CRLF line endings were preserved.
- No executables, APKs, XML, device loaders, partition images, or drivers were altered or run.
- This verifies the static copy/patch mechanism, not the toolbox's runtime safety or the accuracy of all translations.
