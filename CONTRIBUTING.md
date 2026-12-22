# Contributing to SliversKit

SliversKit is a teaching codebase. Changes are judged first on correctness
and on how clearly they explain the framework, then on features.

## Setup

```sh
flutter --version   # 3.50.0 stable or newer
flutter pub get
flutter test
```

## Workflow

1. Open an issue describing the change before starting anything large.
2. Branch from `main`: `feature/<topic>`, `fix/<topic>` or `docs/<topic>`.
3. Keep pull requests focused on one change.
4. Before pushing, run what CI runs:

   ```sh
   dart format .
   flutter analyze --fatal-infos
   flutter test
   ```

5. Add a line to `CHANGELOG.md` under *Unreleased*.

## Code standards

- Follow [Effective Dart](https://dart.dev/effective-dart) and the lints in
  `analysis_options.yaml`. CI fails on any analyzer message.
- Import Material from `package:material_ui/material_ui.dart`. Files that
  need no Material widgets import `package:flutter/widgets.dart` or
  `rendering.dart` instead.
- Whoever creates a controller or notifier disposes it. Widgets that receive
  one from a parent never dispose it; say so in the doc comment.
- No scrollable nested inside another scrollable on the same axis.
- Add no third-party dependency without a decision record in
  `docs/decisions/`.

## Framework claims

Explanations of framework behavior, in code comments, UI text or docs, must
be checked against the framework source of the version in
`docs/architecture/environment.md`, and preferably pinned by a test. If a
statement depends on a Flutter version, say which.

## Render objects

For anything under `lib/shared/slivers/` or a custom `RenderSliver`:

- Document how each `SliverGeometry` field is computed.
- Test boundaries: zero extent, exactly scrolled off, below the fold,
  overscroll.
- Put tests in `test/rendering/`.

## Performance claims

Never state a performance result that was not measured. Record the device,
build mode, Flutter version and raw numbers alongside the claim.

## Adding an episode

1. Implement it in `lib/features/episodes/episode_NN/`.
2. Register its demo in `lib/features/episodes/episode_demos.dart`.
3. Set its `status` in `lib/shared/models/episode_catalog.dart`.
4. Write `docs/episodes/episode_NN.md`.
5. Add `examples/episode_NN/main.dart` as a standalone entry point.
6. Update `docs/ROADMAP.md` and the episode table in `README.md`.
