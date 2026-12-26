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
