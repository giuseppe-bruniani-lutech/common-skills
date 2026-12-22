# Tasks, implementation, and change control

This document supports `SKILL.md`. Follow its approval rules before each phase transition.

## Task plan

1. Read the approved requirements and design.
2. Create `tasks.md` in the spec directory with an approval state of `pending`.
3. Divide the work into small, verifiable tasks with stable IDs such as `T1`.
4. For each task, record its status, prerequisite task IDs, requirement and acceptance criterion IDs, and verification.
5. Use `not started`, `in progress`, `blocked`, or `done` as the task status.
6. Record `none` when a task has no prerequisites.
7. Include implementation and verification work. Include integration checks when relevant.
8. Verify that every acceptance criterion maps to at least one task and one check.
9. Verify that all prerequisite IDs exist and that the dependency graph has no cycles.
10. Present the plan and request explicit approval.
11. Record `approved` only after the user explicitly approves this version.

## Implementation and verification

1. Select a `not started` task only when all its prerequisites are `done`.
2. Mark the task `in progress` before work starts.
3. Implement the task within the approved requirements and design.
4. Run its specified checks. Record the commands and results in `tasks.md`.
5. Mark the task `done` only when its work and checks succeed.
6. If a task cannot proceed, mark it `blocked` and record the reason.
7. Continue with other ready tasks when that does not bypass a blocker or an approval gate.
8. After implementation, verify every acceptance criterion against recorded evidence.
9. Report incomplete work, failed or unavailable checks, and any remaining risk.

Do not mark a task or criterion complete based only on an intention or an unrun check.
Use the repository's normal versioning and testing rules.

## Change control

- If an approved requirement changes, update `requirements.md` and set its approval state to `pending`.
- Mark affected design and task approvals `pending`. Request approval again in phase order.
- If only an approved design changes, update `design.md` and set its approval state to `pending`.
- Mark the affected task plan `pending`. Request approval again in phase order.
- If only the approved task plan changes, update `tasks.md` and request its approval again.
- Pause affected implementation until the required approvals are recorded.
- Reassess completed tasks and checks affected by the change. Reopen them when their evidence is no longer valid.
- Keep stable IDs where their meaning is unchanged. Record removed or replaced IDs and the reason.
