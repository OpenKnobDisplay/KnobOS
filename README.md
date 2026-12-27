# KnobOS

Freie Firmware für den **Waveshare ESP32-P4-Knob-Touch-AMOLED-1.75** (rundes 466×466-AMOLED, Drehring,
Touch, Akku) mit **mehreren Apps** – bedient wie eine Smartwatch:

- **Gehäusetaste** wechselt zwischen Uhr und zuletzt genutzter App; zweimal kurz gedrückt öffnet sie die App-Auswahl: die gewählte App groß in der Mitte, Drehring oder
  Wischen blättert, Tippen auf ein Symbol öffnet es.
- **Einstellungen** sind eine eigene App (Display, Standby, WLAN, Updates, Sprache und die Einstellungen
  jeder App).
- **Standby** zeigt die Uhr; die erste Berührung weckt.

| | | |
|:-:|:-:|:-:|
| <img src="docs/img/de/auswahl-soknob.webp" width="220" alt="SoKnob"> | <img src="docs/img/de/auswahl-homeknob.webp" width="220" alt="HomeKnob"> | <img src="docs/img/de/uhr.webp" width="220" alt="Uhr"> |
| SoKnob | HomeKnob | Uhr |

Bilder aus dem Simulator. **Anleitung:** [Deutsch und Englisch](docs/README.md) · **Guide in English:** [docs](docs/README.md)

> **Status: frühe Version.** Fehler und Wünsche bitte als Issue melden. Apps: [SoKnob](https://github.com/OpenKnobDisplay/SoKnob) (Sonos) und
> [HomeKnob](https://github.com/OpenKnobDisplay/HomeKnob) (Smarthome über ioBroker).

## Installieren

Im Browser (Chrome oder Edge am Computer, Gerät per USB-C): **[Web-Flasher](https://openknobdisplay.github.io/KnobOS/)**.
Danach führt das Gerät durch die WLAN-Einrichtung. Spätere Versionen kommen über WLAN (Einstellungen → Update).
Wer von SoKnob oder HomeKnob wechselt und beim Installieren nicht löscht, behält WLAN, Einstellungen und Anmeldungen.

Alle Dateien liegen auch bei den [Releases](https://github.com/OpenKnobDisplay/KnobOS/releases).

## Bausteine

| Projekt | Rolle |
|---|---|
| [KnobCore](https://github.com/OpenKnobDisplay/KnobCore) | Kern: Board, Display, Touch, Ring, Akku, WLAN, OTA, Rahmen der Oberfläche, App-Auswahl |
| [SoKnob](https://github.com/OpenKnobDisplay/SoKnob) | Sonos-App, läuft auch allein |
| [HomeKnob](https://github.com/OpenKnobDisplay/HomeKnob) | Smarthome-App, läuft auch allein; braucht den Adapter [ioBroker.homeknob](https://github.com/OpenKnobDisplay/ioBroker.homeknob) |
| KnobOS (dieses Repo) | steckt die Apps zu einer Firmware zusammen |

Abhängigkeiten kommen beim Bauen über den Komponenten-Manager von ESP-IDF direkt von GitHub (keine lokalen
Kopien).

## Bedienung

| Wo | Gehäusetaste kurz | zweimal kurz | Ring | Tippen | Wischen nach rechts |
|---|---|---|---|---|---|
| App-Auswahl | Uhr (Standby) | zuletzt genutzte App | blättert reihum | auf ein Symbol: öffnet es | blättert (auch nach links) |
| in einer App | Uhr (Standby) | App-Auswahl | wie in der App | wie in der App | wie in der App |
| Einstellungen | Uhr (Standby) | App-Auswahl | blättert | Eintrag bearbeiten, App-Seite öffnen | zurück zur Übersicht |
| Uhr / Display aus | zuletzt genutzte App | App-Auswahl | weckt | weckt | – |

Gehäusetaste halten öffnet überall das Menü Ausschalten/Neu starten. Langes Halten auf dem Display
schickt in den Standby.

## Apps wählen

Welche Apps in die Firmware kommen, steht in `firmware/apps.txt`, eine je Zeile, in der Reihenfolge der
App-Auswahl:

```text
soknob
homeknob
```

Nicht gewählte Apps werden weder geladen noch gebaut, kosten also weder Flash noch RAM. Ohne die Datei zu
ändern: `KNOBOS_APPS=homeknob idf.py -C firmware build` (Umgebungsvariable) oder
`-DKNOBOS_APPS="soknob;homeknob"` beim Konfigurieren. Unbekannte Namen brechen den Bau mit einer Liste der
bekannten Apps ab.

Bekannte Apps stehen im Katalog `firmware/cmake/apps.cmake`, dazu ihre Komponenten in
`firmware/main/idf_component.yml`. Eine App bringt dafür mit:

- auf dem Gerät eine Funktion `const knob_app_t *f(void)` (Name, Modul, Start, WLAN-Haken; bei SoKnob
  `sok_knob_app()` aus `sok_start.h`),
- Funktionsnamen mit eigenem Vorsatz (`sok_…`, `hk_…`): Alle Apps landen in einem Programm, gleiche Namen
  brechen den Bau ab,
- im Simulator eine CMake-Datei, ihr Modul und optional `void hooks(knob_sim_app_t *)` (Optionen, Start),
- ihre Übersetzungen im Ordner `lang/` einer Komponente (KnobCore findet sie von selbst).

Beim Konfigurieren entsteht daraus eine Tabelle (`knobos_apps.c` bzw. `knobos_sim_apps.c` im
Build-Ordner); `main.c` sammelt die Apps daraus ein und verteilt Start und Haken an alle.

## Bauen

```bash
# Gerät (ESP-IDF v6.1)
source ~/.espressif/tools/activate_idf_v6.1.1.sh
idf.py -C firmware build
idf.py -C firmware -p /dev/cu.usbmodem… -b 921600 flash

# PC-Simulator (SDL2, LVGL lädt CMake selbst)
cmake -S firmware/sim -B firmware/sim/build -G Ninja && cmake --build firmware/sim/build
firmware/sim/build/knobos_sim            # Optionen: --help; ohne Netz: --demo --hk-demo
bash firmware/tools/doc_shots.sh         # Bilder der Doku neu aufnehmen (docs/img)
```

KnobCore und die Apps kommen beim Bauen von GitHub. Wer an ihnen selbst arbeitet, setzt die
Umgebungsvariablen `KNOBCORE_PATH` bzw. die der App (`SOKNOB_PATH`, `HOMEKNOB_PATH`, siehe Katalog) auf die Arbeitskopien;
dann wird von dort nichts geladen.

Aufbau: `firmware/main/main.c` übergibt `knob_start()` statt eines App-Moduls den Umschalter
`ui_apps_module()` aus KnobCore. Er legt jede App in einen eigenen Behälter, zeigt die App-Auswahl und die
App „Einstellungen“ und gibt Takt und Eingaben an die App vorn weiter. Eine App meldet dafür im Modul
(`ui_module.h`) Symbol, Farbe, ihre Einstellungen und `show()`.

Noch offen: Apps lassen sich am Gerät noch nicht ausblenden.

## Release

`firmware/version.txt` und die Überschrift in `CHANGELOG.md` setzen, `idf.py update-dependencies`, committen, Probelauf mit
`bash firmware/tools/release.sh` (`serve` startet dazu den Web-Flasher lokal). Der Tag `vX.Y.Z` baut auf GitHub Release
und Web-Flasher (`.github/workflows/release.yml`).

## Lizenz

Apache License 2.0, siehe [LICENSE](LICENSE). Unabhängiges Hobbyprojekt, nicht von Waveshare.
