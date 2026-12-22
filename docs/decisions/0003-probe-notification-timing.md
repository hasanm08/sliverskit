# 0003 — SliverProbe notifies after the frame

Status: accepted (2026-12-07)

## Context

`RenderSliverProbe` learns a sliver's constraints and geometry inside
`performLayout`. The natural consumer is a widget that displays them, but
calling `setState` during layout throws.

## Options

1. **Notify synchronously** and require listeners to be layout-safe. Every
   UI consumer would need its own deferral.
2. **Notify in a microtask.** Works, but the point at which the callback
   runs relative to the rest of the frame is not a named scheduler phase,
   which makes the behavior harder to document and test.
3. **Notify in a post-frame callback.** Deterministic: always after paint of
   the frame that produced the snapshot.
4. **Paint the readout in the same render object.** Zero latency, but ties
   the probe to one presentation.

## Decision

Option 3. `SliverProbeController` stores the snapshot immediately, so
`value` is always current, and calls `notifyListeners` once in a post-frame
callback, skipping it when the snapshot is unchanged.

## Consequences

- Listeners can call `setState` freely.
- A readout is exactly one frame behind the probed sliver. At 60 Hz this is
  not perceptible in an inspector panel.
- Tests pump once more after a scroll before reading a readout.
- Episode 02 may add an overlay painted in the same frame (option 4) where
  frame-exact visuals matter.
