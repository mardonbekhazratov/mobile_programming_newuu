# Motion Lab — Notes

## Assets (Source & Licence)

- **Lottie (`assets/lottie/heart.json`)**: `TwitterHeart.json` from [airbnb/lottie-ios](https://github.com/airbnb/lottie-ios/blob/master/Tests/Samples/TwitterHeart.json) — Apache License 2.0.
- **Rive (`assets/rive/vehicles.riv`)**: `vehicles.riv` from [Rive CDN / Rive Community](https://cdn.rive.app/animations/vehicles.riv) — Creative Commons Attribution 4.0 (CC BY 4.0).

---

## Checkpoint Questions

1. **Trace one frame of the explicit demo, from the screen refresh to the rotated logo.**
   - `Ticker` (created by `SingleTickerProviderStateMixin` on `_ExplicitDemoState` in `lib/demos/explicit_demo.dart`): fires on each display VSync frame and passes elapsed time to the controller.
   - `AnimationController` (`_controller` in `lib/demos/explicit_demo.dart`): maps elapsed time / `duration` (2 s) into a linear `0.0..1.0` value and notifies listeners.
   - `CurvedAnimation` (`_turns` in `lib/demos/explicit_demo.dart`): reads `_controller.value` and applies `Curves.easeInOut` to produce the curved `turns` value.
   - `RotationTransition` (built in `_ExplicitDemoState.build` in `lib/demos/explicit_demo.dart`, backed by `AnimatedWidget`): listens to `_turns` and updates a `Transform` widget's rotation matrix without rebuilding the outer `Scaffold`.
   - Render object (`RenderTransform`, created by Flutter's `Transform` widget in the rendering layer): applies the rotation matrix during layout/paint to rotate the `FlutterLogo` on screen.

2. **Implicit or explicit: for each, name one demo in your app that uses it and the reason that choice fits. When would you switch from one to the other?**
   - **Implicit**: `ImplicitDemo` (`lib/demos/implicit_demo.dart`) uses `AnimatedContainer`, `AnimatedOpacity`, `AnimatedPadding`, `AnimatedAlign`, and `AnimatedDefaultTextStyle`. It only needs to transition between two UI states when `_big` toggles, with no need to pause, scrub, or repeat.
   - **Explicit**: `ExplicitDemo` (`lib/demos/explicit_demo.dart`) uses `AnimationController` because the user can start, reverse, repeat, ping-pong, stop, and scrub the animation with a `Slider`.
   - **When to switch**: Switch from implicit to explicit when you need lifecycle control (`forward`, `reverse`, `repeat`, `stop`), scrubbing, physics simulations, or multiple coordinated intervals on one timeline. Switch from explicit to implicit when you only animate between property target values on state changes.

3. **What does a `Tween` decide and what does a `Curve` decide? For `Tween<double>(begin: 100, end: 200)` at half the duration, what is the value with `Curves.linear`, and is it larger or smaller with `Curves.easeIn`?**
   - `Tween` decides the **output range of values** (mapping `0.0..1.0` to `begin..end`).
   - `Curve` decides the **rate of progress over time** (how `t` in `0.0..1.0` eases in/out before entering the `Tween`).
   - At `t = 0.5`:
     - With `Curves.linear`: `0.5` -> `100 + (200 - 100) * 0.5 = 150.0`.
     - With `Curves.easeIn`: **smaller** than `150.0` because `easeIn` starts slowly (`easeIn(0.5) < 0.5`).

4. **What does a `Hero` need to find its partner, and what does `AnimatedList` need to stay in step with your data? What goes wrong in each case when that is missing?**
   - `Hero` needs an identical `tag` on both the source route and destination route. If tags differ, no flight occurs; if two `Hero` widgets share the same `tag` in the same subtree/route, Flutter throws an assertion error (`There are multiple heroes that share the same tag within a subtree`).
   - `AnimatedList` needs its `GlobalKey<AnimatedListState>` (and matching `insertItem` / `removeItem` calls whenever the backing list changes). If the backing list and `AnimatedListState` get out of sync, the list displays the wrong item or throws a `RangeError`.

5. **Why must every `AnimationController` be disposed, and why is the `vsync` argument required? Give the bug each rule prevents.**
   - **`dispose()`**: Releases the underlying `Ticker` when the `State` is removed. Without it, Flutter throws `"Ticker was not disposed"` (`"disposed with an active Ticker"`) in debug mode and leaks the active ticker/memory in release mode.
   - **`vsync`**: Connects the `Ticker` to the widget tree's `TickerProvider` so ticks synchronize with screen refreshes and automatically mute when the route/subtree is off-screen. Without it, hidden animations would waste CPU/battery ticking in the background and could tear frames out of sync with display refresh.

---

## Inline Questions (Parts 1–5)

### Part 1
- **Decision tree first question (`docs.flutter.dev/ui/animations`)**: Whether the animation is a drawing-based animation (use a third-party tool like Lottie/Rive) or a code-based widget animation.
- **Three rows in T2 that are really uses of a controller (explicit)**: `3 · Pre-canned` (`animations` package transitions), `8 · Shared element` (`Hero`), and `10 · Animated list` (`AnimatedList` / `AnimatedGrid`).
- **`timeDilation = 5.0` built-in animation slowed down**: The `MaterialPageRoute` route transition (and InkWell tap ripple) also runs 5× slower.

### Part 2
- **Tapping FAB twice quickly in `ImplicitDemo`**: It turns around smoothly from its current interpolated width/color instead of jumping or restarting from `100`. This shows an implicit animation always starts from its *current* displayed value.
- **Changing `begin: 0` to `begin: 0.5` in `TweenDemo`**: `begin` is used only on the very first build before any target change; once `_target` changes via `setState`, `begin` is ignored and the animation interpolates from its current value to the new `end`.
- **Curve in T6 that overshoots**: `Curves.elasticOut` goes past its end point and springs back. Yes, it is still a `Tween` between two values (`0` and `1`), because `Curve.transform(t)` outputs values briefly outside `0..1` and `Tween.lerp` extrapolates accordingly.
- **T4 (`Curves.easeOutBack`)**: Adds a slight overshoot past the target alignment before settling back into place.
- **T5 (removing `ValueKey(count)`)**: Without `ValueKey(count)`, Flutter reuses the same `Text` element and sees no child change, so `AnimatedSwitcher` does not play the fade/scale transition.

### Part 3
- **Commenting out `_controller.dispose()` while Repeat is active**: Throws a `FlutterError` (`_ExplicitDemoState#... was disposed with an active Ticker`), caused by the `AnimationController` created in `_ExplicitDemoState` still running after `dispose()`.
- **Changing `damping: 12` to `damping: 30`**: With `damping: 30` the card returns smoothly without bouncing/overshooting. Critical damping is `2 * sqrt(180 * 1) ≈ 26.83`, so any damping `>= 26.83` eliminates overshoot.
- **Overlapping intervals in `StaggeredDemo`**: `_width` (`0.25..0.6`) and `_radius` (`0.5..0.8`) overlap on `0.5..0.6`, and `_radius` (`0.5..0.8`) and `_color` (`0.75..1.0`) overlap on `0.75..0.8`. To make them strictly sequential, use non-overlapping slices such as `0.0..0.25`, `0.25..0.5`, `0.5..0.75`, and `0.75..1.0`.
- **`AnimatedBuilder` vs `setState` in `addListener`**: `setState` rebuilds the entire `_StaggeredDemoState` widget subtree (`Scaffold`, `AppBar`, `FAB`, etc.) on every frame; `AnimatedBuilder` rebuilds only the subtree returned by its `builder`.

### Part 4
- **Two Heroes with the same tag on one screen**: Throws `"There are multiple heroes that share the same tag within a subtree"` when the route transition / Hero flight begins (during `Navigator.push`).
- **Why `removeItem` needs a builder**: The item has already been removed from `_items`, so `AnimatedList` can no longer read it from `_items` by index while the exit animation plays; the builder captures the removed data in a closure to render the outgoing widget.
- **`FadeThroughTransition` vs `SharedAxisTransition`**: `SharedAxisTransition` tells the user two screens are next to each other in space (e.g., onboarding steps with Back/Next). `FadeThroughTransition` is for unrelated top-level destinations (e.g., bottom navigation tabs: Inbox, Starred, Onboarding).
- **T14 (`AnimatedList` -> `AnimatedGrid` in two columns)**: Replaced `AnimatedList`/`GlobalKey<AnimatedListState>` with `AnimatedGrid`/`GlobalKey<AnimatedGridState>` and added `gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 2.2)`.

### Part 5
- **Removing `super(repaint: progress)`**: The wave stops moving. Setting `shouldRepaint` to `true` does not fix it because `shouldRepaint` is only checked when the widget itself rebuilds with a new `CustomPainter` instance, and `_CustomDemoState.build` is not called on every animation tick.
- **Lottie JSON (`heart.json`) `fr`, `ip`, `op`**: `fr = 60`, `ip = 0`, `op = 116`. Duration = `(116 - 0) / 60 = 1.9333... s` (~1933 ms), matching `composition.duration`.
- **Rive state machine vs Lottie**: A Rive state machine can blend and transition interactively between multiple states/animations at runtime based on typed inputs (`bool`, `number`, `trigger`) without rebuilding or managing timelines manually in code.
- **When `CustomPainter` beats Lottie**: Smaller bundle size (no JSON asset), direct access to Flutter `Theme` colors and dynamic runtime data (charts, gauges, audio waveforms), and full programmatic control per pixel/path.
