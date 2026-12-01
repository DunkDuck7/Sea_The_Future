# Sea the Future: hi-fi prototype (SwiftUI, iOS 17)

## Set up
1. Xcode > File > New > Project > **iOS** > App. Interface: SwiftUI. Language: Swift.
2. Delete the generated `ContentView.swift` and the generated `@main` app file (for example `MyApp.swift`).
3. Drag in `CoastalARApp.swift`, `Model.swift`, `ARScene.swift`, `Screens.swift` (tick "Copy items if needed").
4. Project > target > General > Minimum Deployments: **iOS 17.0** (16.1 is the lowest that works).
5. Pick your iPhone as the destination, set Signing > Team to your Apple ID, press Cmd-R.

## Turn on the real camera (needed, or the app crashes when you switch it on)
1. Project > target > **Info** tab.
2. Hover over any row, click the **+**, and choose **Privacy - Camera Usage Description**.
3. For the value type something like: Sea the Future uses the camera to show the cliff edge lines.
4. Run on a real iPhone (the Simulator has no camera). In the app: Settings > Use the camera.
5. On the live view, drag up or down to line the lines up with the real horizon.

## Using it for the video
- Home > Live AR View > tick the three boxes > live view.
- Drag the time slider (Past, Now, 2050, 2100). Flip Lower | Higher to see the lines move.
- Long-press the dark "Edge: 9 m ahead" pill to show the Step back warning (facilitator trigger).
- Right-hand buttons: Explain, Log photo, How sure?. Send to scientists leads to Your contribution, then My contributions.
- Record with Control Centre > Screen Recording.

## Change the font later
`Theme.displayFontName` in `Model.swift` is nil, so titles use system rounded. To use a downloaded font, add the font file to the project (tick the target), add it under Info > "Fonts provided by application", and set `displayFontName` to its PostScript name, for example "Outfit-SemiBold".

## Be honest about the data
The distances, ranges and counts in `SiteData` are made up to make the prototype feel finished. Say that in the report (for example: "illustrative values"), and do not present them as real projections.
