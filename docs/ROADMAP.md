# Roadmap

Progress checklist for the four development phases. Update it in the same
change that completes an item.

## Phase 1 — Foundation

- [x] Inspect environment and record version assumptions
- [x] Project structure, lints, CI workflow
- [x] Theme and navigation
- [x] Episode model and catalog
- [x] Home dashboard with searchable catalog
- [x] Episode explorer
- [x] Shared components: `SliverProbe`, snapshot readout, extent bar
- [x] Playground: Sliver Inspector
- [x] Architecture Explorer with viewport schematic
- [x] Tests for all of the above
- [ ] License chosen and `LICENSE` added (waiting on the maintainer)
- [ ] First commit pushed to GitHub (requires explicit authorization)

## Phase 2 — Core slivers

- [ ] Episode 01 — Understanding Slivers
- [x] Episode 02 — Constraints & Geometry
- [x] Episode 03 — NestedScrollView discovery dashboard
- [ ] Episode 04 — CustomScrollView Mastery
- [ ] Episode 05 — SliverPersistentHeader
- [x] `examples/episode_02` entry point
- [x] `examples/episode_03` entry point
- [ ] `examples/episode_01`, `examples/episode_04` … `examples/episode_05` entry points
- [x] `docs/episodes/episode_02.md`
- [x] `docs/episodes/episode_03.md`
- [ ] `docs/episodes/episode_01.md`, `episode_04.md` … `episode_05.md`

## Phase 3 — Advanced rendering

- [ ] Episode 06 — Masonry Feed (with built-in vs custom vs package study)
- [ ] Episode 07 — Custom RenderSliver
- [ ] Episode 08 — Performance Lab
- [ ] Episode 09 — Custom SliverGrid
- [ ] `docs/benchmarks/` methodology and measured results
- [ ] Golden tests for custom render objects

## Phase 4 — Final showcase

- [ ] Episode 10 — Scroll-Driven Animations and showcase app
- [ ] Playground: sliver combinations and grid configuration
- [ ] API documentation pass for `lib/shared/`
- [ ] Final README with device screenshots

## Known limitations

- `SliverProbe` readouts trail the probed layout by one frame (by design;
  see ADR 0003).
- `SliverSnapshot.paintStart` and the extent bar assume a forward growth
  direction and a sliver that is a direct child of the viewport.
- The viewport schematic models non-pinned box slivers only.
- References are copyable text; the app cannot open URLs (ADR 0002).
- Only a dark theme exists.
