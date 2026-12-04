# CLAUDE.md

Guidance for AI agents (and people) working on this repository. Read this and `README.md` before changing anything.

## What this is

**Sea the Future** is a high-fidelity SwiftUI prototype for a university HCI project. It is a demo for user testing and a video, not a production app. It has no backend, no networking and no persistence. All figures are illustrative.

## Ground rules

1. **Do not change the design or behaviour unless asked.** The screens, wording, colours, layout and flow match a tested paper prototype. Refactors must look and behave exactly the same. If you spot a typo or a UX problem, mention it to the user instead of fixing it silently.
2. **Keep the S-numbers.** Screens are numbered S1 to S11 to match the paper prototype (S8 is the edge warning overlay on S3). Keep these numbers in doc comments and preview names.
3. **Keep the data honest.** Never present the numbers in `SiteData` or `Epoch` as real projections. New figures go in those two files, never inline in views.
4. **No new dependencies.** SwiftUI, UIKit and AVFoundation only. No Swift packages and no ARKit.
5. **You probably can't build here.** Xcode only runs on macOS. If you can't run `xcodebuild`, say so, keep changes small and careful, and ask the user to build (**⌘B**) and send any errors.

## Project facts

- Open `Sea_the_future_HCI.xcodeproj`. The project file is the newer `project.xcproj` format.
- The `Sea_the_future_HCI/` folder is a **synchronised folder**: any file added inside it is compiled automatically. **Don't edit `project.xcproj` to add files.**
- Target: iOS 17.0+, iPhone and iPad only. Don't use APIs newer than iOS 17 without an `if #available` check.
- Swift 5 language mode, with **default actor isolation set to MainActor**, so all types are main-actor isolated unless marked otherwise.
- **Member import visibility is on.** Import every module whose members you use (for example `import Combine` for `@Published`, `import UIKit` for `UIView` or haptics). Relying on SwiftUI to import them for you can fail to build.

## Architecture

- **One shared state object.** `AppState` (an `ObservableObject`) is created in `SeaTheFutureApp` and injected with `.environmentObject`. Screens read it with `@EnvironmentObject private var app: AppState`. Screen-only state (a text field, a sheet flag) stays in `@State` inside the screen.
- **Value-based navigation.** `RootView` owns `NavigationStack(path: $app.path)`. Push a screen with `NavigationLink(value: Screen.x)` or by appending to `app.path`. Multi-step jumps live in `AppState` (`returnToLiveView()`, `submitPhoto(...)`).
- **Drawn scene, not AR.** The drawn cliff stands in for the camera so the prototype can be tested away from the coast. "Use real camera" is a prototype-only switch, not part of the design being tested.
- **Drawing details.** `CliffScene` draws the cliff top in a fixed 296 × 496 design space (`SceneGeometry`) scaled to fit. `EpochOverlay` draws the edge lines for each time over it. With "Use real camera" on (Settings, under "Prototype only"), `CameraFeed` shows the real camera underneath the overlays.
- **Camera.** `CameraController` owns one shared session. A session can only feed one preview, so only the most recently shown `CameraPreviewView` is connected, and the session keeps running between screens (it stops 1.5 s after the last preview leaves). Don't start or stop the session from views. Photos from Log photo are stored in `Contribution.photo`, in memory only, and shown with `ContributionPhoto`.
- **Timeline.** `Epoch` lists the slider stops (1950, 2000, Now, 2050, 2100) and where each edge sits. Keep as many past stops as future ones so Now stays in the middle. The slider, overlays and VoiceOver all read from it, so a new date only needs changes in `Epoch.swift` (and a drawing case in `EpochOverlay` if it needs a new style).

## Where things go

| Kind of code | Folder |
|---|---|
| App entry, navigation, shared state | `App/` |
| Plain data types and illustrative figures | `Model/` |
| Colours, fonts, button style, shared components | `Design/` |
| Drawing and camera | `Scene/` |
| A screen | `Screens/` (one file per screen; related files share a subfolder, like `Screens/LiveAR/`) |
| Preview helpers | `Support/` |

A view used by only one screen is a `private struct` in that screen's file. Move it to `Design/Components.swift` once a second screen needs it.

## Conventions

- The app is **light mode only** (`.preferredColorScheme(.light)` on `RootView` and on sheets). Add it to any new sheet or standalone preview.
- Use `Theme` colours and `Theme.display(_:)` for titles. Don't write colours inline (the scene's own palette in `CliffScene.swift` is the exception).
- Buttons: `.buttonStyle(.app(.primary))`, `.app(.outline)`, `.app(.onDark)` or `.app(.onDarkOutline)`. This works on `NavigationLink` too.
- Light, scrolling screens use `Page { ... }`. White panels use `.card()`.
- Use `.foregroundStyle`, not the deprecated `.foregroundColor`.
- Every type gets a one-line `///` doc comment saying what it is (and its S-number for screens). Comment *why*, not *what*.
- Split a long `body` into `private var` sections (`topBar`, `toolRail` and so on) or private subviews.
- Keep accessibility: labels on icon-only buttons, `.accessibilityHidden` on decorative images, and adjustable actions on custom controls.

## Previews

Every screen file ends with a `#Preview` named after its S-number, built with `AppPreview`. That runs the real app opened on that screen, so navigation works in the canvas:

```swift
#Preview("S6 How sure?") {
    AppPreview(path: [.safety, .live, .howSure])
}
```

Give `path` the screens in the order a user would tap through them. Use the `configure` closure for special states, for example `AppPreview(path: [.safety, .live]) { $0.showEdgeWarning = true }`. When you add a screen, add its preview.

## Adding a screen

1. Add a case to `Screen` with its S-number comment.
2. Create `Screens/NewThingView.swift` with a `///` doc comment and a `#Preview` using `AppPreview`.
3. Map the case to the view in `RootView.destination(for:)`.
4. Link to it with `NavigationLink(value: Screen.newThing)`.
5. Update the structure list in `README.md`.

## Before you finish

- Search for leftovers: unused types, old names, `foregroundColor`.
- Check that every new file is inside `Sea_the_future_HCI/` and that no type name is declared twice.
- Update `README.md` and this file if you changed the structure or a convention.
- Tell the user exactly what changed, and ask them to build and check the previews.
