# Software Engine

Deterministic software delivery workflow for messy prompts:
`spec -> plan -> implement -> verify -> repair -> review -> finalize`.

## Contract
- Intake always creates/updates `TASKSPEC.md` in project scope.
- L2+ tasks always create project artifacts under `projects/<slug>/`.
- Two-way door changes proceed by default with rollback trail.
- One-way door actions require explicit approval/standing policy.
- Completion requires review gate pass + fresh verification artifacts.
