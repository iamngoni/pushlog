---
name: Pushlog
description: One mark for every push-up.
colors:
  lime: "#C8F135"
  on-lime: "#14160E"
  on-lime-2: "#465415"
  by-hand: "#66830F"
  page-light: "#FFFFFF"
  page-dark: "#11130C"
  ink-light: "#14160E"
  ink-dark: "#F3F6E8"
  ink-2-light: "#55594A"
  ink-2-dark: "#B3B8A4"
  slot-light: "#EEF1E5"
  slot-dark: "#1F2318"
  blue-light: "#2E49EE"
  blue-dark: "#97A8FF"
  red-light: "#C5311B"
  red-dark: "#FF806C"
typography:
  number:
    fontFamily: "Barlow Condensed"
    fontWeight: 600
  lead:
    fontFamily: "Barlow"
    fontSize: "22px"
    fontWeight: 600
  action:
    fontFamily: "Barlow"
    fontSize: "19px"
    fontWeight: 600
  section:
    fontFamily: "Barlow"
    fontSize: "18px"
    fontWeight: 600
  row:
    fontFamily: "Barlow"
    fontSize: "17.5px"
    fontWeight: 500
  body:
    fontFamily: "Barlow"
    fontSize: "17px"
    fontWeight: 500
    lineHeight: 1.35
  note:
    fontFamily: "Barlow"
    fontSize: "15px"
    fontWeight: 500
    lineHeight: 1.3
rounded:
  sheet: "34px"
  block: "24px"
  button: "18px"
  smallButton: "14px"
  lane: "12px"
  laneTiny: "6px"
components:
  button-main:
    backgroundColor: "{colors.ink-light}"
    textColor: "{colors.page-light}"
    typography: "{typography.action}"
    rounded: "{rounded.button}"
    height: "60px"
  button-quiet:
    backgroundColor: "{colors.slot-light}"
    textColor: "{colors.ink-light}"
    rounded: "{rounded.button}"
    height: "60px"
---

# Design System: Pushlog

## One mark for every rep

Every push-up leaves a mark, and everything in the app is drawn with those
marks: today's sets, a month of history, a friend's day, the plan, the watch.
Nobody has to learn a chart, because it is a picture of what they did.

| Mark | Means |
|---|---|
| Tall, with a slanted top | A rep counted by the camera. The deeper it went, the taller it stands. |
| Flat, all one height | A rep of unknown depth: added by hand, or counted before depth was kept. |
| A small tick on the floor | A rep still to go. |

A mark never claims more than is known. A rep with no measured depth is flat,
not given a likely height. Friends' reps are flat for the same reason: their
depth is not shared.

When lanes are stacked every rep takes the same width, so a longer lane is
always more reps.

## Where it lives

The code is the source of truth. A page never writes its own colour, size,
corner or duration. If a value is missing, add it here so it exists once.

| Concern | File |
|---|---|
| Colours and the four themes | `lib/core/configs/app_theme.dart` |
| Typefaces and sizes | `lib/core/configs/app_type.dart` |
| Page measurements | `lib/core/configs/app_layout.dart` |
| Corners | `lib/core/configs/app_radius.dart` |
| Durations and curves | `lib/core/configs/app_motion.dart` |
| Taps you can feel | `lib/core/configs/app_haptics.dart` |
| Icons (Phosphor, cut down to the ones in use) | `lib/core/configs/app_icons.dart` |
| Marks | `lib/core/views/widgets/rep_marks*.dart`, `rep_lane.dart` |
| Buttons | `pushlog_button.dart`, `button_tone.dart`, `button_size.dart` |
| Pages, sheets, tabs | `pushlog_page.dart`, `pushlog_sheet.dart`, `pushlog_tab_bar.dart` |
| Messages | `notice.dart` |
| The watches | `ios/PushlogWatch/WatchTheme.swift`, `android/wear/…/WearTheme.kt` |

`flutter test tool/screens` draws every page in light and dark. Look at them
after changing anything above.

## Colour

Each colour means one thing.

- **Lime** is reps you have done, and nothing else. It is never a button, a
  link or a highlight. When the day is finished the whole page turns lime.
- **Blue** is body weight, and the one point under your finger.
- **Red** is heart rate, and anything that deletes.
- **Ink** is words and buttons.
- **Grey lanes** are friends, so a lime lane is always yours.

There are four themes: `light`, `dark`, `finished` for a day that is done, and
`floor` for counting. The counting screen stays dark in a light room because
it is read from an arm's length away.

Nothing is told by colour alone. Depth has height, sets have numbers, and
every state has words.

Words reach at least 4.5:1 on whatever they sit on, and marks at least 3:1.
`test/core/configs/app_theme_test.dart` checks every pair in every theme.

## Type

**Barlow Condensed** is for numbers and the largest titles. It is narrow, so
"132/150" fits the width of a phone at a size you can read from the floor.
**Barlow** is for everything you read as a sentence.

- The number leads. On Today it is the largest thing on the page, and on the
  counting screen it is nearly all of it.
- Sentence case everywhere. No all-caps labels and no widened letters.
- Figures line up in columns only where they sit in a column or tick in place.
- Text grows with the phone's setting. Where a fixed lane cannot, the words
  move under it rather than being cut off.

## Buttons

- **Main**: solid ink. The one thing to do next, at most one on a page.
- **Quiet**: the colour of an empty lane. Available, not pushing.
- **Remove**: quiet, with red words, on the page that offers it.
- **Remove for good**: soft red, on the sheet that has just said what is lost.

Everything that can be done is visible and says what it does. A swipe or a
long press may be a shortcut, and is never the only way in.

Nothing is smaller than 44 by 44 to tap. A control settles slightly under a
finger. There is no ripple.

## Pages

Four tabs: Today, History, Friends, You. The tab you are on is solid and bold,
so it can be told apart without colour.

Groups are separated by space and a thin rule. There are no cards, shadows,
floating buttons or overlapping surfaces. A sheet rises over the page for one
short job and says what its button will do: "Add 10 reps", not "Save".

Messages appear at the top, in the opposite of the page colour, because the
bottom is where the thumb is. One that can be undone carries Undo.

A page with nothing in it says what it is for and offers the first step.

On a tablet the same page is drawn larger (`TabletZoom`). On a phone turned on
its side it keeps to a column.

## Motion

Things move to explain a change, never to decorate one. A mark rises when a
rep is counted, a lane fills, and the page takes half a second to turn lime so
that it is seen. Every duration goes through `AppMotion.duration`, which is
zero for anyone who has asked their phone for less motion.

## The words

Short, plain and exact. Say what happened and what to do next. "4 to go in set
3" rather than "Almost there!". Rest is part of the plan and is never called a
miss, and nothing here shames anyone. Say "about" when a figure is an
estimate, and say where it came from.

## Without seeing it

`test/app/views/screen_reader_test.dart` opens every page as a screen reader
does. Everything that can be tapped says what it is, nothing is said twice, and
two controls on one row can each be reached.

A set can be counted by hand wherever the camera cannot be used.

## Never

- Lime for a button, a link, a heading or decoration.
- A depth that was not measured.
- Someone else's depth, times or body weight, unless they chose to share it.
- Mascots, badges, coins, confetti, or guilt.
- Medical, calorie or body-shape claims.
- Shadows, outlined text boxes, or all-caps labels.
