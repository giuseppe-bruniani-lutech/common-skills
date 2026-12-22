---
name: mykiro
description: Use for a requirements-first, spec-driven workflow with explicit approvals, technical design, traceable tasks, implementation, and verification.
---

# myKiro

Use this skill when the user requests `/mykiro` or asks for a requirements-first, spec-driven workflow.
This skill guides an agent. It does not provide the native Kiro interface or its execution features.

## Rules

- Follow the user's language and the repository's instructions.
- Use the user's request as input. Do not treat it as approval of a generated document.
- Require explicit user approval at each gate. Silence, defaults, and autopilot mode are not approval.
- Stop at each gate and request approval through the host's user-input mechanism.
- If that mechanism is unavailable, present the document and stop until the user replies.
- Never infer approval from a request to revise, a question, or a partial response.
- Do not create the next phase's artifact before the user approves the current phase.
- Do not implement product changes before the user approves the task plan.
- Record decisions, open questions, and approval state in the relevant spec document.
- If a blocker requires a decision, ask the user and pause the affected work.

## Workflow

1. Select a short, lowercase `feature-slug` in kebab-case.
2. Store the spec in `.kiro/specs/<feature-slug>/` in the target project.
3. If that path already exists, read its documents and continue from their recorded state.
4. Read `requirements-design.md` in this skill directory. Follow the requirements phase.
5. Present `requirements.md` and wait for explicit approval.
6. Follow the design phase in `requirements-design.md`.
7. Present `design.md` and wait for explicit approval.
8. Read `tasks-implementation.md` in this skill directory. Create `tasks.md`.
9. Present `tasks.md` and wait for explicit approval.
10. Implement ready tasks, update their status, and verify the result as `tasks-implementation.md` directs.

Create spec documents only when their phase starts. Do not overwrite an existing spec without reading it.
If the user requests a change, apply the change-control rules in `tasks-implementation.md`.
If the user stops after a phase, preserve the current documents and approval state.
