# Installation

[Overview](../README.md) · **Installation** · [Usage](usage.md)

## What you need

- **Waveshare ESP32-P4-Knob-Touch-AMOLED-1.75** (with or without battery).
- A **USB-C data cable** and a computer with **Chrome or Edge**.
- A **2.4 GHz Wi-Fi**; the device's radio does not support 5 GHz.
- A phone for the Wi-Fi setup.
- For the app SoKnob: Sonos speakers on the same network. For HomeKnob: ioBroker with the adapter
  [ioBroker.homeknob](https://github.com/OpenKnobDisplay/ioBroker.homeknob). One of the two is enough.

## 1. Flash the firmware

1. Open the **[web flasher](https://openknobdisplay.github.io/KnobOS/)** in Chrome or Edge.
2. Connect the device via USB (no USB hub), choose **Install**, then the serial port.
3. On the first installation confirm "Erase device". Installing takes about 5 minutes.

If the computer does not detect the device: **hold BOOT, plug in, release**, then try again.

Without a browser, flash `knobos-<version>-full.bin` from the latest
[release](https://github.com/OpenKnobDisplay/KnobOS/releases) with `esptool` (erases Wi-Fi and settings):

```bash
esptool --chip esp32p4 write-flash 0 knobos-<version>-full.bin
```

## 2. Set up Wi-Fi

1. The display shows a **QR code**: the device has opened its own hotspot.
2. Scan the QR code with the phone camera and join. If the setup page does not open by itself, the display shows
   a second QR code with the address.
3. Choose your home network, enter the password, tap **Connect**.

If the device later cannot find its Wi-Fi, the setup opens by itself after about 12 seconds. By hand:
Settings → Wi-Fi.

## 3. Set up the apps

- **SoKnob** finds the speakers by itself. Connecting Spotify:
  [SoKnob guide](https://github.com/OpenKnobDisplay/SoKnob/blob/main/docs/en/installation.md#3-spotify-optional).
- **HomeKnob** finds the adapter by itself and shows a code for pairing:
  [HomeKnob guide](https://github.com/OpenKnobDisplay/HomeKnob/blob/main/docs/en/installation.md#3-pair-with-the-adapter).

If you switch from SoKnob or HomeKnob and do not erase the device, Wi-Fi, settings and sign-ins are kept.

## Updates

Settings → tap **Update** to look for a new version, tap again to install it. On battery this needs at least 30 %
charge. Over USB: as for the installation, but without "Erase device"; Wi-Fi and settings are kept.

## Reset

Settings → **Factory reset** → tap twice erases Wi-Fi, settings and sign-ins.

## Troubleshooting

| Problem | Solution |
|---|---|
| Network missing from the list | It only transmits on 5 GHz or is too far away. |
| Device does not respond | Hold the case button → "Restart". Holding very long (6 s) switches it off hard. |
