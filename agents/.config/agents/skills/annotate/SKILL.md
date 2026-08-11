---
description: Annotate code with reasoning comments explaining its current state.
disable-model-invocation: true
name: annotate
---

Annotate the code with **reasoning** about its current state — not what the code does, but why. Every annotation is **self-contained**: the why must follow from the code and the comment alone.

## What to annotate

Every non-obvious decision or constraint:

- Design decisions and why the code takes its shape
- Performance, security, or correctness trade-offs
- Assumptions the code depends on
- Sharp edges and future landmines

Never reference history or previous state — no git history, no "before this change", no conversation context. A previous state is fair game only when visible in the code (a nearby value, a prior line, a sibling branch).

## Push back until it reads

Ask the user with `question` when the reasoning is not clear from the code. Do not accept vague answers. Push back until the reasoning is self-contained. Apply the answer as a comment. You are the author's accountability partner, not a scribe.

## When NOT to annotate

- Self-documenting code — trivial loops, obvious getters, standard patterns
- Language idioms the reader is expected to know
- Standard library / framework calls with no hidden gotchas
- The entire reasoning dump at the top of a file — put reasoning next to the code it explains

## Style

- One or two lines per annotation. Place above the code it explains, not inline.
- Match the project's comment syntax (`//`, `#`, `/* */`, etc.)
- When a whole module shares one piece of reasoning, a single top-level comment beats repeating it
- Follow ASD-STE100 Simplified Technical English: short sentences, active voice, one meaning per word.
- Match the user's voice: direct, fluff-free, no preamble. Grammar is a suggestion.

## Example

```python
# Bloom filter for 10M-cardinality set.
# False positives are acceptable (cache miss).
seen = BloomFilter(capacity=10_000_000, error_rate=0.01)
```

## Completion criterion

Every non-obvious decision in the code has a self-contained inline comment. Every file in scope has been visited and either annotated or explicitly judged self-documenting. If any annotation is not self-contained, it is not done.
