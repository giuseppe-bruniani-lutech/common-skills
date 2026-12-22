# Requirements and design

This document supports `SKILL.md`. Follow its approval rules before each phase transition.

## Requirements phase

1. Inspect relevant project context and identify the problem, users, scope, constraints, and assumptions.
2. Ask the user about decisions that materially affect the requirements. Do not invent answers.
3. Create `requirements.md` in the spec directory.
4. Assign a stable ID such as `R1` to each requirement.
5. Write user stories when they clarify who needs the behavior and why.
6. Give each acceptance criterion a stable ID such as `R1.AC1`.
7. Write measurable acceptance criteria. Use EARS-style conditions when applicable.
8. Include relevant errors, boundaries, non-functional needs, and explicit exclusions.
9. Record unresolved questions and an approval state of `pending`.
10. Present the document and request explicit approval. Resolve questions before approval.
11. Record `approved` only after the user explicitly approves this version.

EARS-style example: `When the user submits a valid form, the system shall save the request.`
Use other clear, testable wording when this pattern does not fit.

## Design phase

1. Read the approved requirements and inspect the relevant code and interfaces.
2. Create `design.md` in the spec directory.
3. Describe the proposed architecture, affected components, interfaces, data flow, and relevant tradeoffs.
4. Address failure handling, security, migration, and compatibility when they apply.
5. Define a verification approach that maps each acceptance criterion to a check.
6. Map each design decision or component to the requirement IDs it supports.
7. Record assumptions, open questions, and an approval state of `pending`.
8. Present the document and request explicit approval. Resolve questions before approval.
9. Record `approved` only after the user explicitly approves this version.

If design reveals a missing or changed requirement, return to the requirements gate.
Do not silently change an approved requirement.
