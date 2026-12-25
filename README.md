# widgetbook-kiki

A [Widgetbook](https://www.widgetbook.io) catalog in Flutter web for keeping reusable screens and components as a
reference. It has no backend.

## Contents

Micro-interactions in dark liquid glass, drawn with one fragment shader:

| Example | How to use it |
|---|---|
| Liquid Copy | Tap to copy a link |
| Hold to Delete | Press and hold until the bar is full |
| Slide to Pay | Drag the knob to the end |
| Voice Note | Tap to record (the waveform is simulated) |
| Elastic Volume | Drag left or right |
| Share Bloom | Tap Share, then one of the four buttons |
| Live Search | Tap the button, type, press Enter |
| Cart Stepper | Add, change the count, then tap the count to confirm |
| Theme Switch | Tap to switch |

Finished examples start again when tapped.

Screens:

| Example | How to use it |
|---|---|
| OTP Login | Log in, type the code shown in the Code knob, then sign out. The password field splits into six boxes |
| Catch the Button | The Sign in button runs from the pointer until the email and an 8-character password are filled |
| Aurora Login | Sign in with the demo login on the card. A wrong password turns the sky red |
| Slingshot Password | Type a password and press Create account. A weak one such as `Summer2026!` is thrown out, 15+ characters like `paper lamp river` open the app |
| Dots to OTP | Log in, then type the code shown in the Code knob. The password dots swell into the code boxes and end as a tick |
| Live Profile Sign-up | A page for a desktop window. Press Sign up and fill in the form: the profile on the right follows every letter. Type the code from the message, drag the photo onto the circle, frame it and create the account |

## Run

```bash
cd apps/app
flutter run -d chrome
```

## Adding a component

1. Create it under `apps/app/lib/`.
2. Register it in `apps/app/lib/catalog.dart`.
3. In `apps/app`, run `flutter analyze` and `flutter test`.
