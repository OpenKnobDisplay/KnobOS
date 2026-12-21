# KnobOS

Freie Firmware für den **Waveshare ESP32-P4-Knob-Touch-AMOLED-1.75** (rundes 466×466-AMOLED, Drehring,
Touch, Akku) mit **mehreren Apps** – bedient wie eine Smartwatch:

- **Gehäusetaste** öffnet die App-Auswahl, der Drehring blättert, Tippen öffnet die App.
- **Einstellungen** sind eine eigene App (Display, Standby, WLAN, Updates, Sprache und die Einstellungen
  jeder App).
- **Standby** zeigt die Uhr; die erste Berührung weckt.

> **Status: in Arbeit.** Erste App: [SoKnob](https://github.com/timo-g/SoKnob) (Sonos). Geplant:
> [HomeKnob](https://github.com/timo-g/HomeKnob) (Smarthome per MQTT).

## Bausteine

| Projekt | Rolle |
|---|---|
| [KnobCore](https://github.com/timo-g/KnobCore) | Kern: Board, Display, Touch, Ring, Akku, WLAN, OTA, Rahmen der Oberfläche, App-Auswahl |
| [SoKnob](https://github.com/timo-g/SoKnob) | Sonos-App, läuft auch allein |
| [HomeKnob](https://github.com/timo-g/HomeKnob) | Smarthome-App, läuft auch allein (geplant) |
| KnobOS (dieses Repo) | steckt die Apps zu einer Firmware zusammen |

Abhängigkeiten kommen beim Bauen über den Komponenten-Manager von ESP-IDF direkt von GitHub (keine lokalen
Kopien).

## Lizenz

Apache License 2.0, siehe [LICENSE](LICENSE). Unabhängiges Hobbyprojekt, nicht von Waveshare.
