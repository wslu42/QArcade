# <Working title> design brief

- Creator and intended players — <names, solo or multiplayer, experience>
- One turn — <player action, measurement, visible consequence>
- Base — <framework path, revision, variant and reason>
- Constraints — <qubits, depth, bit order, shots, reserved buttons>
- Layout — <128×128 regions, contrast, timing and feedback>
- State — <what persists during editing, after Run and on reset>
- Outcomes — <success, partial, unstable, loss and retry behavior>
- Scope — <first playable milestone and explicit exclusions>
- Sources — <original, reused and generated components, permission gaps>
- Collaboration — <AI tasks, human reviewer, publication boundaries>

## Acceptance tests

| Starting state | Inputs | Expected display and state |
| --- | --- | --- |
| Empty grid | <run> | <baseline> |
| Deterministic | <sequence> | <exact outcome> |
| Sampled | <sequence and repeats> | <allowed outcomes> |
| Failure | <sequence> | <feedback and recovery> |
| Completion | <hold, release, restart> | <reset and no stray input> |
