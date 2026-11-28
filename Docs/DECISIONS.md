# DECISIONS

## ADR-001: Repository as source of truth — 2026-11-28
Use `GOren98/MagicLibrary`, short-lived feature branches, review/PR into `main`. Do not overwrite unknown user changes.

## ADR-002: Engine baseline — 2026-11-28
Unity 6.3 LTS, provisional exact pinned revision `6000.3.20f1`. Actual editor installation and exact-package resolution are unverified. Do not silently upgrade.

## ADR-003: Layering
Keep domain pure C# without UnityEngine. Introduce application, infrastructure, and presentation assemblies as code grows; avoid empty abstraction factories now.

## ADR-004: Game rules
Treat gameplay specifics as pending official `MagicLibrary_Development.md`. Runtime models are provisional. No invented gameplay rules or balance constants.

## ADR-005: Initial scaffold
Use hand-authored version/manifest and minimal domain/test assembly since Unity Editor is unavailable. An Editor-generated template and full ProjectSettings cannot be verified or recreated reliably here.
