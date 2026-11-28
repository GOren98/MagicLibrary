# ARCHITECTURE

## Target
Unity 6.3 LTS 2D, Android first, single-player, no backend/network. Unity uGUI + TextMeshPro planned. Use Domain -> Application -> Infrastructure/Presentation dependencies only outward from pure game rules; composition root wires services.

## Current P0 foundation
- Domain pure C# assembly: `MagicLibrary.Domain` with `noEngineReferences: true`.
- Serializable DTOs represent runtime state; IDs identify independent entities.
- Validation checks basic archive and bookshelf referential integrity.
- Editor-only NUnit tests added, not executed in this environment.

## Planned interfaces (not yet implemented)
- Application use cases are the sole writer of game state.
- Infrastructure will implement versioned JSON save, backups, recoverability, and clock abstraction.
- Centralized deterministic economic settlement will run before modifying production rates.
- Presentation uses MVP and reusable prefab/card views.

## Project generation note
This repository contains a **hand-authored Unity-compatible scaffold**, not Unity Editor-generated assets. The first editor launch must create/import project settings and a scene; generated .meta files should be committed afterwards. Avoid claiming editor verification before successful launch.
