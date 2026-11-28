# DECISIONS

## ADR-001 — Repository as source of truth (2026-11-28)
Use GOren98/MagicLibrary with feature branches and reviewed PRs.

## ADR-002 — Engine pin (2026-11-28)
Use official Unity 6.3 LTS exact Editor version 6000.3.20f1. Windows execution unverified.

## ADR-003 — Pure Domain Layer
Unity-independent core C# assembly; application, infrastructure and presentation expanded when required.

## ADR-004 — Canonical game design
Do not invent game balance; MagicLibrary_Development.md not yet in repo.

## ADR-005 — Windows bootstrap
Install Unity Hub and Unity CLI with winget, prefer current Unity CLI; Hub CLI fallback because deprecated from Hub 3.18. Editor creates missing scene and prefab automatically using scripts. Do not overwrite existing assets.

## ADR-006 — Package dependencies
Remove standalone com.unity.textmeshpro@3.0.9 (originally for older Editors); in Unity 6, TextMeshPro comes with uGUI 2.x. Pin com.unity.ugui@2.0.0 and com.unity.test-framework@1.5.1 pending on-machine package resolution/lock file.

## ADR-007 — Android builds
Development APK uses BuildPipeline with Android IL2CPP ARM64; release signing and store bundles are later-phase tasks.
