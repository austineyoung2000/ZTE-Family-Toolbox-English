# Offline English localization

The version 2 catalog covers the reviewed script UI, diagnostic/log messages, device and region display labels and text documentation in the test version 2026121801.

## Apply

With Python 3.10+ installed, run from the repository root:

```powershell
python localization/apply.py "C:\\path\\to\\original-toolbox" "C:\\path\\to\\english-toolbox"
```

Use the root containing the original `中兴家族工具箱.bat` and `bin` directory. The English destination must not exist, must be outside the original, and is a new copy. The helper refuses mismatched files or an altered inventory, and verifies the output hashes and original inventory before reporting success.

The catalog is divided into five parts. Each record specifies the original encoding, exact input and result SHA-256, and permitted display-only spans; documentation-only records may replace the full document. The original inventory pins every file, including binaries. The initial `main-menu.json` is historical and is not used by the version 2 helper.

No toolbox executables or shell commands are executed by the helper. This is a static verification, not a Windows runtime test. Use a disposable Windows VM disconnected from a phone for initial functional review.
