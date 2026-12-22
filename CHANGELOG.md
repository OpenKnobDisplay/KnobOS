# Changelog

All notable changes to KnobOS are listed here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
[Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- Repository set up (README, license, changelog).
- First firmware and PC simulator: app picker (carousel with glass icons: turn or swipe, tap opens), the Settings app (device settings
  plus a page per app) and SoKnob as the first app. Side button: app → picker → watch face → picker.
- CI: builds simulator and firmware from GitHub on every change and weekly.
- App list: `firmware/apps.txt` picks the apps built into the firmware (or `KNOBOS_APPS`); known apps
  are listed in `firmware/cmake/apps.cmake`. Apps not picked are neither fetched nor built.
- Updates identify themselves as KnobOS instead of SoKnob.
- HomeKnob as the second app (smart home via the ioBroker adapter `homeknob`), with its page in Settings.

### Fixed
- Builds from GitHub now include the English SoKnob texts and the fix for the freeze with a rotated screen.
- Side-button menu: KnobOS icon instead of initials, hint line no longer cut off.
- Turning the ring brightens a dimmed display in the app picker and Settings too.
- Turning the ring also wakes the device from the watch face when the app picker or Settings was open.
