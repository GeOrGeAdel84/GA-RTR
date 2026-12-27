# GA-RTR — test scenarios

Two kinds of checks: what the app must do on a router, and what the UI must do on the phone.
The widget tests in `test/` render every screen; run them with:

```bash
flutter test                 # render + behaviour checks
flutter test --update-goldens # refresh the reference images in screenshots/
```

## Router behaviour

| # | Scenario | Expected |
| --- | --- | --- |
| R1 | Router answers SSDP and serves a device description | App shows the model and vendor, and lists UPnP as a working route |
| R2 | Router serves `tr64desc.xml` with DeviceInfo | App shows model, firmware, uptime |
| R3 | Router advertises WLANConfiguration:1 | Wi-Fi list shows SSID1 with its band from the channel |
| R4 | Change SSID on a TR-064 router | `SetSSID` returns a response; the list refreshes with the new name |
| R5 | Change key on a TR-064 router | `SetSecurityKeys` returns a response; failure is reported, not swallowed |
| R6 | Change channel | `SetChannel` is sent with the typed channel |
| R7 | Router advertises Hosts:1 | Device list shows host name, IP, MAC, active state |
| R8 | Router exposes no host list | Device screen says so and offers the local network scan |
| R9 | Router refuses a write | The app shows the refusal with the router's own message |
| R10 | No router on the network | Home shows not connected, sample data is marked, nothing pretends to be a reading |
| R11 | Wrong router credentials | Sign-in fails with a message; nothing is saved |
| R12 | Speed test with internet | Real download and ping numbers, byte count shown |
| R13 | Speed test with no internet | Fails with a message; no numbers are invented |
| R14 | Time limit on Huawei HG family | Rule posted to the parental control page; refusal reported |
| R15 | Time limit on a model with no such page | The row is marked not available and names the model |

## App behaviour

| # | Scenario | Expected |
| --- | --- | --- |
| A1 | First launch | Arabic RTL, dark theme, splash with the GA-RTR logo |
| A2 | Switch to English | Whole app flips to LTR English and stays after restart |
| A3 | Toggle theme | Light and dark both keep contrast; choice survives restart |
| A4 | Kill and reopen | Saved router, language and theme are restored from the phone |
| A5 | No network permission for SSID | App still works, shows the network name as unknown |
| A6 | Log screen | Shows the run, copy puts it on the clipboard, clear empties it |
| A7 | Every screen with sample data | All tabs and flows are clickable and show the sample line |
| A8 | Long device names | Rows truncate instead of overflowing |

## What the screenshots are, and are not

The images in `screenshots/` are **renders, not device shots**. They come from the Flutter
golden pipeline: the real widget tree of each screen, drawn by the engine at 390x844, with the
sample gateway loaded. Nothing was photographed on a phone - this build environment has no
Android device and no emulator.

The set covers: home dark, home light, devices, per-device limits, speed, log, networks, and
account in English light. The tick and dash list on the home screen is generated from the
capabilities the detected driver reported, so a render of it is a render of real logic, not a
picture of a mock-up.

## What has not been proven

| Claim | Status |
| --- | --- |
| UPnP / IGD and TR-064 SOAP shapes | written to the published protocol, exercised against the protocol structure; **never run against a physical router** |
| Huawei HG / DN8245V-56 web login and pages | written from published behaviour; **never run against a physical unit** |
| ZTE ZXHN and TP-Link pages | same; **never run against a physical unit** |
| Per-device cut, time limit, speed cap | the calls exist per family; **success or refusal on real hardware is unverified** |
| Install on a phone | APK builds, signs and verifies; **never installed on a device from here** |
| Web page in a browser | build compiles, every asset serves 200 locally; **the live paint was not observed here** (headless Chrome does not run the Flutter bootstrap in this sandbox) |
| Speed test | real download and latency against a public endpoint, by construction; not calibrated against a known line |

What would close the gaps: one Vodafone or Orange Huawei ONT and one TP-Link or ZTE box on a
test network, plus a phone to install the APK on.

## What is not covered by the tests

- No physical router was available, so R1–R15 are checked against the protocol shape and the
  mock responses, not against hardware.
- The browser build cannot open SOAP to the LAN, so its router calls are sample data by design.

## Biometric unlock (1.1)

| # | Step | Expected |
|---|------|----------|
| B1 | Phone with a fingerprint or face enrolled, app installed | Account screen shows "Unlock with fingerprint / Face ID" with the switch off |
| B2 | Turn the switch on | Router login sheet opens; the biometric switch is there and off |
| B3 | Type the router password, turn the biometric switch on, tap Sign in | Sign-in succeeds, the login is written to the Android Keystore / iOS Keychain, the switch on the account screen is on |
| B4 | Close the app fully, reopen, tap "Log in to a new router" | "Unlock with biometrics" button at the top of the sheet |
| B5 | Tap it and pass the fingerprint prompt | Signed in with the stored password, sheet closes |
| B6 | Tap it and cancel the prompt | "Biometrics did not pass" note, the password fields stay usable |
| B7 | Fail the fingerprint 5 times | System prompt falls back to the device PIN or refuses; the password form is still there |
| B8 | Phone with no fingerprint enrolled | Switch is greyed out with "No fingerprint or face is enrolled on this phone" |
| B9 | Web page | Switch is greyed out with "Biometrics work in the Android or iPhone app" |
| B10 | Account screen, tap "Delete the saved login" | Vault entry removed, switch off, next unlock needs the password |

Log lines: `bio ready=… on=… platform=…`, `bio saved behind biometrics ip=…`,
`bio prompt passed=…`, `bio unlock ok=…`, `bio saved login deleted`.

## Page transition on the web build

The cause here is inferred from a screenshot of a split frame he sent, not observed in a
reproduction. Seven captures on the live URL at 390x844 with an iPhone user agent, plus a
desktop-to-phone resize in the middle of a session, all painted fully. What the sent frame
matches is the route slide: the app had no page-transition theme, so the platform default
slid the new screen in from the leading edge - the left edge in Arabic RTL - while the home
screen stayed painted behind it.

The fix removes the mechanism rather than a reproduced bug: one fade transition
(`GaPageTransitions` in lib/theme.dart) on every platform, so no frame can put two screens
side by side. If a split is still seen after this build, it is a different fault and the
report needs the phone model, the browser, and whether the frame was caught during or after
the transition.

| # | Step | Expected |
|---|------|----------|
| T1 | Phone, open the page, tap the speed tile | Speed screen fades in from 4% below; home never appears beside it |
| T2 | Repeat 20 times, including a fast double tap | Same, no frame with two screens |
| T3 | Rotate the phone on a screen, then navigate | Same |
