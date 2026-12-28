# Changelog

All notable changes to KnobOS are listed here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
[Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.3.0] – 2026-12-28

### Added
- Laying the palm on the display sends the knob to standby at once. A hand on the display no longer triggers taps or swipes
  (setting "Palm: standby").
- Settings, "Battery": a rough estimate of the remaining time and, on USB, of the time until full. It calibrates itself to the battery.
- Setting "Tap to wake (battery)": when off, the touch chip sleeps too while the display is off. Lifting, turning and the button still wake the knob.
- Start screen: a soft glow behind the dial grows with the progress.
- App picker: turning the ring fast spins the carousel like a wheel of fortune; it always stops on the next app.

### Changed
- Contains SoKnob 0.5.0 and HomeKnob 0.4.0.
- New app icons: fine glass lines on a glowing background.
- On battery the display now goes completely off soon after the clock appeared ("Hide clock (battery)", 30 seconds by default).
  A tap then shows the clock for 10 seconds, a second tap opens the app. Lifting, turning or the button leads straight to the app.
- Faster start.

### Removed
- "Dark at night (battery)": no longer needed, the display goes off by itself.

### Fixed
- An error on the bus to the radio chip while waking up could restart the knob. It now carries on.
- Waking up on battery: if the display does not start, the knob tries again instead of restarting at once.
- Opening an app for the first time no longer stutters.

## [0.2.0] – 2026-12-25

### Added
- Wi-Fi setup opens by itself when the saved network cannot be found, after about 12 seconds, and says why. Only while the
  knob is in use; "Cancel" keeps it closed until the network was back.
- Clock brightness is set separately for USB and battery, like the clock itself.
- Setting "Dark at night (battery)": no standby clock between the chosen hours (default 11 pm to 6 am).
- SoKnob: mute on the device by tapping the volume display.

### Changed
- Side button: one short press leads from an app to the clock and from the clock back to the app used last; two short
  presses open the app picker, and lead from there back to the app.
- Much longer battery life: on battery the knob goes to standby after 30 seconds, turns the radio off 5 seconds later, also while
  music plays, and lets the processor sleep while the clock stays on. Automatic power-off is off by default.
- Both apps respond at once after waking, reconnect faster and send what you set as soon as the network is back.
- Calmer waking from the standby clock, better readable text on tinted glass.
- Wi-Fi setup: the list of networks fills while the search runs, and "Search again" can be tapped at any time.
- Updates are looked for once a day while the knob is in use, no longer only after a restart.

### Fixed
- A new accent colour is used everywhere at once.
- HomeKnob: dimmers that report their level quickly no longer shift the value you are setting.
- The Wi-Fi setup page showed no networks for up to 30 seconds.
- Unplugging USB could turn the display off at once, and the warning "Battery almost empty" was lost in standby.
- With a rotated display the standby clock appeared upside down for a moment when waking up.
- SoKnob: connecting Spotify no longer breaks off on battery. HomeKnob: the display no longer stays on for minutes on
  battery when the known adapter does not answer.

## [0.1.0] – 2026-12-22

First release: several apps on one device. Install it from the browser with the [web
flasher](https://openknobdisplay.github.io/KnobOS/).

### Added
- Two apps: [SoKnob](https://github.com/OpenKnobDisplay/SoKnob) (remote control for Sonos speakers) and
  [HomeKnob](https://github.com/OpenKnobDisplay/HomeKnob) (smart home via the ioBroker adapter `homeknob`).
- App picker: a carousel with glass icons. Turn or swipe to move, tap to open. The side button leads from an app to
  the picker, from there to the watch face and back.
- Settings app: device settings (display, standby, Wi-Fi, language, updates) plus a page per app.
- Updates over Wi-Fi (Settings → Update).
- Switching from the separate SoKnob or HomeKnob firmware without erasing keeps Wi-Fi, settings and sign-ins.
- App list for your own builds: `firmware/apps.txt` picks the apps built into the firmware (or `KNOBOS_APPS`); known
  apps are listed in `firmware/cmake/apps.cmake`. Apps not picked are neither fetched nor built.
- PC simulator with the same apps.

[Unreleased]: https://github.com/OpenKnobDisplay/KnobOS/compare/v0.3.0...HEAD
[0.3.0]: https://github.com/OpenKnobDisplay/KnobOS/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/OpenKnobDisplay/KnobOS/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/OpenKnobDisplay/KnobOS/releases/tag/v0.1.0
