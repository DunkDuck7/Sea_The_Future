# Sea the Future

A high-fidelity SwiftUI prototype for an HCI project. It shows people standing on a cliff top how the edge has moved in the past and where it is likely to be in 2050 and 2100, and lets them send photos to scientists.

The numbers in the app are **illustrative**, made up so the prototype feels finished. See [Be honest about the data](#be-honest-about-the-data).

## Open and run

1. Double-click `Sea_the_future_HCI.xcodeproj` to open it in Xcode. Don't open the folder itself.
2. At the top of the Xcode window, pick an **iPhone simulator** (for example iPhone 17) or your own iPhone. The app runs on iPhone and iPad with iOS 17 or later.
3. Press **⌘R** to run.

To run on your own iPhone, set **Signing & Capabilities > Team** to your Apple ID first.

## Previews (the panel on the right)

Every screen has a preview at the bottom of its file.

1. Open any screen file, for example `Screens/HomeView.swift`.
2. Press **⌥⌘↩** (Option-Command-Return), or choose **Editor > Canvas**.
3. If it says "Preview paused", press **⌥⌘P**.

Each preview runs the whole app, already on that screen, so all the buttons and Back work. Choose a different screen from the tabs along the top of the canvas. If the buttons don't respond, make sure the canvas is in **Live** mode (the play button at the bottom of the canvas), not **Selectable**.

## Project structure

```
Sea_the_future_HCI/
├── App/            Entry point, navigation and shared state
│   ├── SeaTheFutureApp.swift   @main
│   ├── RootView.swift          NavigationStack and the Screen → view map
│   └── AppState.swift          Everything the screens share
├── Model/          Plain data types
│   ├── Screen.swift            One case per screen (S2 to S11)
│   ├── Epoch.swift             Time slider stops: 1950, 2000, Now, 2050, 2100
│   ├── Options.swift           Emissions, tide, waves, units, text size
│   ├── Contribution.swift      A sent photo, plus sample data
│   └── SiteData.swift          Illustrative text and figures for the demo site
├── Design/         Look and feel shared by every screen
│   ├── Theme.swift             Colours and fonts
│   ├── AppButtonStyle.swift    The full-width rounded button
│   ├── Components.swift        Page, card(), StatBox, SourcesSheet
│   └── Haptics.swift           Vibrations
├── Scene/          The drawn cliff, the overlays and the camera
│   ├── SceneGeometry.swift     296 × 496 design space and today's edge
│   ├── CliffScene.swift        The drawn cliff top, and LiveBackdrop
│   ├── EpochOverlay.swift      Edge lines and labels for each time
│   └── CameraFeed.swift        Real camera (Settings > Prototype only > Use real camera)
├── Screens/        One file per screen, named as in the paper prototype
│   ├── HomeView.swift          S1
│   ├── SafetyView.swift        S2
│   ├── LiveAR/                 S3, its time slider, and S8 (edge warning)
│   ├── ExplainView.swift       S4
│   ├── AddPhotoView.swift      S5
│   ├── HowSureView.swift       S6
│   ├── ContributionView.swift  S7
│   ├── HowItWorksView.swift    S9
│   ├── SettingsView.swift      S10
│   └── MyContributionsView.swift S11
└── Support/
    └── AppPreview.swift        Lets previews open the real app on any screen
```

Xcode picks up any file you add inside `Sea_the_future_HCI/` automatically. You don't need to add it to the project by hand.

## Common changes

| To change | Edit |
|---|---|
| The dates on the time slider, or where each edge line sits | `Model/Epoch.swift` |
| Distances, counts, site name, app name | `Model/SiteData.swift` |
| Colours or the title font | `Design/Theme.swift` |
| Button look | `Design/AppButtonStyle.swift` |
| What a screen says or shows | That screen's file in `Screens/` |

### Use a different title font

`Theme.displayFontName` is `nil`, so titles use the system rounded font. To use a downloaded font, add the font file to the project, add it under **Info > Fonts provided by application**, and set `displayFontName` to its PostScript name, for example `"Outfit-SemiBold"`.

## Using it for the video

- Home > Live AR View > tick the three boxes > live view.
- Drag the time slider from 1950 through Now (in the middle) to 2100. Flip Lower | Higher to see the future lines move.
- On 2050 or 2100, tap the "How sure?" chip above the slider to see the likely range.
- On Explain, "Show on the cliff" goes back to the live view at 2050.
- Long-press the dark "Edge: 9 m ahead" pill to show the Step back warning (facilitator trigger).
- Right-hand buttons: Explain, Log photo, How sure?. Send to scientists leads to Your contribution, then My contributions.
- My contributions can also be opened straight from Home, without logging a new photo.
- For the real camera: Settings > Prototype only > Use real camera, on a real iPhone (the Simulator has no camera). Drag, pinch or twist on the live view to fit the lines to the real edge (Reset puts them back).
- With the real camera on, tap the shutter on Log photo to take a photo, and Retake photo to redo it. Send to scientists takes one for you if you haven't. The photo then appears on Your contribution and My contributions. Photos stay in memory on the phone and are never uploaded.
- Record with Control Centre > Screen Recording.

## Be honest about the data

The distances, ranges, dates and counts in `SiteData` and `Epoch` are made up to make the prototype feel finished. Say so in the report (for example "illustrative values"), and don't present them as real projections.
