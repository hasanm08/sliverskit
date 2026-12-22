# 0001 — Project structure

Status: accepted (2026-12-07)

## Context

The brief proposed a directory layout and allowed adjustments with a clear
reason.

## Decision

Follow the proposed layout with these changes:

1. **One playground tool instead of three.** The brief lists separate
   constraints, geometry and scroll inspectors. Constraints and geometry are
   the input and output of the same layout call and are only meaningful
   together, so they are one tool: `playground/sliver_inspector/`, which also
   shows the scroll position.
2. **`features/architecture/`** holds the Architecture Explorer, which the
   brief describes but does not place.
3. **Generic widgets live only in `core/widgets/`.** `shared/widgets/` is
   omitted until something sliver-specific but non-visualization needs it.
4. **Directories are created when they have content.** `examples/`,
   `docs/episodes/` and `docs/benchmarks/` appear with the first episode and
   the first measurement, not as empty placeholders.
5. **Episode code lives in `lib/features/episodes/episode_NN/`;** `examples/`
   holds thin standalone entry points that import it, so no code is
   duplicated.

## Consequences

The tree is smaller than the brief's sketch during Phase 1 and grows as
episodes land.
