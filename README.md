# MagicLibrary

Unity 6.3 LTS based single-player idle card game, Android-first.

## Windows quick start

After cloning the repository and checking out the working feature branch (or extracting the repository ZIP and letting setup clone into HOME/MagicLibrary):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\test.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\run.ps1
```

Run `update.ps1 -Branch main` for fast-forward-only sync after integration.
See `Docs/AUTOMATION.md` for full instructions, prerequisites and troubleshooting.

**Status:** Bootstrap scripts and Editor source have been committed, but Windows setup, Unity import, test execution and Android build remain unverified until executed on a Windows Unity installation. The official game specification `MagicLibrary_Development.md` is not yet present.
