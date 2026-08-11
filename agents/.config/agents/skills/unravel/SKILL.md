---
description: Trace architectural complectings and untangle them. Recommends scope before running.
disable-model-invocation: true
name: unravel
---

## Reference

This skill draws on three sources:

- **Rich Hickey — "Simple Made Easy" (2011)**: Simple = one fold/braid (objective). Easy = near at hand (subjective). Complecting (braiding concerns together) is the root of complexity. Compose, don't complect. Evaluate constructs by their artifacts, not their authoring experience.
- **John Ousterhout — "A Philosophy of Software Design"**: Complexity = anything that makes the system hard to understand or modify. Symptoms: change amplification, cognitive load, unknown unknowns. Deep modules (simple interface, complex implementation) beat shallow ones.
- **Dan North — "Best Simple System for Now"**: No speculative code. Meet current requirements only. First Sight (see what's really there) + Second Thoughts (challenge your own assumptions).

## Steps

1. **Clarify scope** — ask what to unravel:
   - Entire system? Module boundary? Single tangled file?
   - If >~15 source files, warn and suggest narrowing to a subsystem.
   - **Complete when**: scope is confirmed by the user.

 2. **Map the complectings** — read every file in scope. For each, identify entanglements using Hickey's lens:
    - **State / time**: mutable state coupled with logic (complects value + time)
    - **State / identity / value**: objects bundling all three
    - **Methods**: function tied to state + namespace
    - **Order dependencies**: results depend on call sequence, iteration order, timing
    - **Implicit protocols**: modules that must be called in a specific order or know each other's internals
    - **Speculative code**: branches, abstractions, or extension points for needs that don't exist yet
    - **ORMs / frameworks**: leaking abstraction, coupling to persistence or infrastructure
    - **Conditionals scattered**: policy and mechanism interwoven
    - If scope exceeds ~8 files, split into batches and fan out to `task` subagents (one batch per subagent). Each returns the same complectings map format.
    - **Complete when**: every category was checked against every file (even if 0 found per category), and a complectings map exists: `{file, line, category, description, severity (1–5)}`.

 3. **Diagnose via symptoms** — assess each complecting against Ousterhout's three symptoms:
    - **Change amplification**: how many places must change for one behaviour change?
    - **Cognitive load**: how much must a reader hold in their head at once?
    - **Unknown unknowns**: is there hidden coupling not visible from the interface?
    - Update each entry in the complectings map with a symptom assessment.
    - **Complete when**: every complecting from step 2 has been assessed against all three symptoms.

 4. **Propose simplifications** — for each complecting, recommend a disentanglement:
     - Replace mutable state with pure values where possible
     - Extract policy from mechanism (rules separate from execution)
     - Collapse shallow modules into deeper ones (or split tangled deep ones)
     - Remove speculative code (if it has no current consumer, delete it)
     - Replace imperative loops with set functions / data-oriented transforms
     - Decouple via explicit data flows instead of implicit shared state
     - **Never propose new abstractions just to "prepare for the future"** — Dan North's BSSN: simplest thing for current requirements only.
     - Flag which simplifications risk behaviour change and need tests.
     - **Complete when**: every complecting from step 3 has a concrete simplification proposal (or an explicit "leave as-is" decision).

 5. **Report** — present findings and discuss with the user:
     - Summary: N complectings found, top severities
     - Your recommended order of attack (biggest complexity yield first)
     - For each candidate: what to change, why, and what it unblocks
      - Do not present a checklist — make a case, ask what they think.
      - **Complete when**: every step 4 proposal has been discussed, priority agreed, and action items are clear.

## Completion criterion

Every file in scope has been read, every complecting found has been mapped and presented, and the user has a prioritized action plan they agree with.
