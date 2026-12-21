# KnobOS

Freie Firmware für den **Waveshare ESP32-P4-Knob-Touch-AMOLED-1.75** (rundes 466×466-AMOLED, Drehring,
Touch, Akku) mit **mehreren Apps** – bedient wie eine Smartwatch:

- **Gehäusetaste** öffnet die App-Auswahl: alle Apps gleichmäßig im Kreis, der Drehring oder der Finger
  am Rand wählt, Tippen auf ein Symbol öffnet es.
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

## Bedienung

| Wo | Gehäusetaste kurz | Ring | Tippen | Wischen nach rechts |
|---|---|---|---|---|
| App-Auswahl | Uhr (Standby) | wählt reihum | auf ein Symbol: öffnet es; in die Mitte: öffnet die gewählte App | – |
| in einer App | zurück zur App-Auswahl | wie in der App | wie in der App | wie in der App |
| Einstellungen | zurück zur App-Auswahl | blättert | Eintrag bearbeiten, App-Seite öffnen | zurück zur Übersicht |
| Uhr / Display aus | App-Auswahl | – | weckt | – |

Gehäusetaste halten öffnet überall das Menü Ausschalten/Neu starten. Langes Halten auf dem Display
schickt in den Standby.

## Bauen

```bash
# Gerät (ESP-IDF v6.1)
source ~/.espressif/tools/activate_idf_v6.1.1.sh
idf.py -C firmware build
idf.py -C firmware -p /dev/cu.usbmodem… -b 921600 flash

# PC-Simulator (SDL2, LVGL lädt CMake selbst)
cmake -S firmware/sim -B firmware/sim/build -G Ninja && cmake --build firmware/sim/build
firmware/sim/build/knobos_sim            # Optionen von SoKnob: --demo, --room, --write …
```

KnobCore und SoKnob kommen beim Bauen von GitHub. Wer an ihnen selbst arbeitet, setzt die
Umgebungsvariablen `KNOBCORE_PATH` und `SOKNOB_PATH` auf die Arbeitskopien; dann wird nichts geladen.

Aufbau: `firmware/main/main.c` übergibt `knob_start()` statt eines App-Moduls den Umschalter
`ui_apps_module()` aus KnobCore. Er legt jede App in einen eigenen Behälter, zeigt die App-Auswahl und die
App „Einstellungen“ und gibt Takt und Eingaben an die App vorn weiter. Eine App meldet dafür im Modul
(`ui_module.h`) Symbol, Farbe, ihre Einstellungen und `show()`.

Noch offen: Die englischen Texte von SoKnob fehlen im Gerätebau von GitHub (Sprachdateien liegen
außerhalb der Komponente), Updates über WLAN sind aus (noch keine Releases).

## Lizenz

Apache License 2.0, siehe [LICENSE](LICENSE). Unabhängiges Hobbyprojekt, nicht von Waveshare.
