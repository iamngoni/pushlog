# Pushlog store pictures

Every picture is a real page of the app, filled with a made-up person's
training, under a few words. Nothing is drawn over a page or moved around on
it, so what a picture shows is what the app does.

## Where they are

| Folder | Used for | Size |
|---|---|---|
| `ios/screenshots/iphone` | App Store, 6.9-inch iPhone | 1320×2868 |
| `ios/screenshots/ipad` | App Store, 13-inch iPad | 2064×2752 |
| `ios/screenshots/watch` | App Store, Apple Watch Series 7 and later | 396×484 |
| `android/screenshots/phone` | Google Play, phone | 1080×1920 |
| `android/graphics/feature-graphic-1024x500.png` | Google Play, top of the listing | 1024×500 |
| `android/graphics/icon-512.png` | Google Play, icon | 512×512 |

They are numbered in the order the listings show them. The first three are all
most people see.

## Drawing them again

```sh
flutter test tool/store
```

This writes the iPhone, iPad and Android pictures and the feature graphic in
place. The words are in `tool/store/pictures.dart`, and the person in them is
in `test/support/demo.dart`. `--dart-define=ONLY=1-today,3-review` draws some
of them, and `--dart-define=OUT=/tmp/store` puts them somewhere else.

The people in the pictures were generated and are nobody. Google Play labels a
picture with a generated face in it, so its own show friends by their initials.

Look at every picture before uploading it. A test cannot tell a good one from
a poor one.

## The watch

Watch pictures are taken from the watch app in the simulator, as it gives
them, with nothing added. A debug build shows any page on its own when it is
told which:

```sh
xcodebuild -project ios/Runner.xcodeproj -target PushlogWatch \
  -configuration Debug-production -sdk watchsimulator build
SIMCTL_CHILD_PUSHLOG_DEMO=today \
  xcrun simctl launch booted za.co.codecraftsolutions.pushlog.watch
xcrun simctl io booted screenshot 1-today.png
magick 1-today.png -alpha off 1-today.png
```

The last line matters. App Store Connect turns away a picture with a
see-through channel, even one that hides nothing.

The pages are the cases of `showDemo` in
`ios/PushlogWatch/WatchSessionManager.swift`. Use a 45 mm watch, which gives
the size App Store Connect asks for.

Wear OS has no pictures yet. It needs square ones of its own before the watch
app can be offered there. Never make one out of a phone or an Apple Watch.
