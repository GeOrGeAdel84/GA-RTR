# GA-RTR

**SMART RTR MANAGEMENT** — إدارة الراوتر من الموبايل. Arabic first, English one tap away,
light and dark, and everything on the phone.

<p align="center">
  <img src="assets/logo_dark.jpg" width="220" alt="GA-RTR">
</p>

## What it is

GA-RTR connects to the router on your own network and lets you do the everyday jobs from the
phone instead of hunting through the router's web page:

- see the router it found (model, WAN address, uptime) and what that router actually exposes
- rename a Wi-Fi network, change its key, change its channel
- see the devices on the network
- block a device, set a data limit, set a time limit (where the router allows it)
- a real internet speed test, measured inside the app
- a diagnostic log you can read, copy and clear

It speaks to the router directly over the LAN. There is no server of ours, no account, no
cloud, and no database: settings live in a small key/value file, cached reads in one JSON
file, the log in a text file, all inside the app's private storage.

## Screens

Rendered from the app's own widget tree (not device shots):

| Home | Devices | Per-device control |
| --- | --- | --- |
| ![](screenshots/home_dark_ar.png) | ![](screenshots/devices_dark_ar.png) | ![](screenshots/limits_dark_ar.png) |

| Speed test | Account | Log |
| --- | --- | --- |
| ![](screenshots/speed_dark_ar.png) | ![](screenshots/account_light_en.png) | ![](screenshots/logs_dark_ar.png) |

## Try it in a browser

<https://georgeadel84.github.io/GA-RTR/> - the same app built for the web, on sample data.
Pages must be set to **main / docs** for that URL to serve.

A browser cannot open SOAP or TR-064 to a router on your network, so the page is for trying the
interface and the flows. The app is what actually drives the router.

## How it talks to a router

Three routes, tried in order, and the app reports what actually answered:

| Route | What it gives | Where it works |
| --- | --- | --- |
| UPnP / IGD (SOAP) | router model and vendor, WAN address and status, port mappings | most home routers |
| TR-064 (SOAP) | device info, Wi-Fi name / key / channel, connected host list | AVM, many Huawei, ZTE and TP-Link boxes |
| The model's own web interface | login, Wi-Fi pages, host pages | Huawei HG8245 / HG8247 / HG8546 (Vodafone and Orange Egypt), ZTE ZXHN H267A / H298A, TP-Link |

Anything a router does not expose is shown as **not available** in the app, not faked. The home
screen has a "what your router supports" list built from what actually answered.

## Honest status

| Area | State |
| --- | --- |
| Discovery (SSDP + gateway probes) | implemented, runs on every start |
| UPnP / IGD reads | implemented, standard SOAP actions |
| TR-064 device info, Wi-Fi read/write, channel, host list | implemented, standard SOAP actions |
| Huawei HG web login and Wi-Fi / host pages | implemented from published behaviour, **not tested on a physical unit** |
| ZTE ZXHN and TP-Link web pages | partially implemented (login, Wi-Fi read, some writes), **not tested on a physical unit** |
| Per-device cut, time limit, speed cap | implemented per family, see the model table below |
| Speed test | real download and latency measurement against a public endpoint |
| Browser build (`docs/`) | the same interface on sample data: a browser cannot open SOAP to your LAN |

## Per-device limits, model by model

| Model family | Cut internet | Time limit | Data quota | Speed cap |
| --- | --- | --- | --- | --- |
| Huawei HG8245H / HG8546M (Vodafone, Orange) | yes - access device page | yes - parental control page | absent on the model | absent on the model |
| Huawei HG8247H / HG8010H | yes - access device page | yes - parental control page | absent | absent |
| ZTE ZXHN H267A / H298A | via MAC filter page | yes - parental control page | absent (rate limit instead) | yes - bandwidth control |
| TP-Link Archer / TL-WR | yes - access control page | yes - parental control page | absent (rate limit instead) | yes - bandwidth control |
| AVM FRITZ!Box (TR-064) | no standard action | no standard action | no | no |

How I know: the columns follow the pages each family actually ships in its own interface. The
app reads the model, offers only the actions that model has, and prints the model name next to
anything it cannot do. None of these vendor calls has been run against a physical box - see
`TESTING.md`. Where a router refuses the write, the app shows the refusal with the router's own
answer instead of reporting success.

## Build

Android, with the command line tools only (no Gradle wrapper needed beyond the Flutter one):

```bash
flutter pub get
flutter build apk --release     # build/app/outputs/flutter-apk/app-release.apk
flutter build web --release --base-href /GA-RTR/
```

## Install

Download one file from the Releases page - one is enough, they are the same build split by CPU:

- `GA-RTR-1.0.0-arm64.apk` - a normal modern phone. Take this one if you are not sure.
- `GA-RTR-1.0.0-armeabi-v7a.apk` - an older 32-bit phone.
- `GA-RTR-1.0.0-x86_64.apk` - an emulator.

Open the downloaded file on the phone. Android will warn that the app is not from Play; allow
installation for your browser or file manager once.

## Test scenarios

`TESTING.md` lists the scenarios the app is built against, and `test/` holds the widget tests
that render each screen.

## Privacy

The app talks to your router on your network, and the speed test downloads from a public
measurement endpoint. Nothing is uploaded, nothing is collected, and there is no analytics.
