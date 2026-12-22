# 0002 — Dependencies, routing and state

Status: accepted (2026-12-07)

## Decision

- **Runtime dependencies: `flutter` and `material_ui` only.** `material_ui`
  is required because Material has moved out of the framework.
  `cupertino_icons` from the template was removed as unused.
- **Routing: framework `Navigator` with `onGenerateRoute`.** Four route
  shapes do not justify a routing package.
- **State: `StatefulWidget`, `ValueNotifier`, `ChangeNotifier`.** State is
  local to each screen.
- **No `url_launcher`.** Links are shown as copyable text. Opening a browser
  is not worth a plugin with platform code on six platforms.
- **Fonts: system fonts only.** Monospace text uses a fallback stack
  (`SF Mono`, `Menlo`, `Roboto Mono`, `Consolas`, `monospace`), so its exact
  appearance varies by platform.

## Revisit when

- Episode 06 evaluates a masonry package against a custom implementation;
  that study will get its own record.
- Web deep links beyond the current four routes are needed.
