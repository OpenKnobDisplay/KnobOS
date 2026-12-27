# Installation

[Übersicht](../README.md) · **Installation** · [Bedienung](bedienung.md)

## Was du brauchst

- **Waveshare ESP32-P4-Knob-Touch-AMOLED-1.75** (mit oder ohne Akku).
- Ein **USB-C-Datenkabel** und einen Computer mit **Chrome oder Edge**.
- Ein **2,4-GHz-WLAN**; 5 GHz kann der Funkchip des Geräts nicht.
- Ein Handy für die WLAN-Einrichtung.
- Für die App SoKnob: Sonos-Lautsprecher im selben Netz. Für HomeKnob: ioBroker mit dem Adapter
  [ioBroker.homeknob](https://github.com/OpenKnobDisplay/ioBroker.homeknob). Eines von beiden genügt.

## 1. Firmware aufspielen

1. Den **[Web-Flasher](https://openknobdisplay.github.io/KnobOS/)** in Chrome oder Edge öffnen (die Seite ist englisch).
2. Gerät per USB anschließen (kein USB-Hub), **Install** wählen, dann den seriellen Anschluss.
3. Bei der ersten Installation „Erase device“ (Gerät löschen) bestätigen. Das Aufspielen dauert etwa 5 Minuten.

Erkennt der Computer das Gerät nicht: **BOOT-Taste halten, einstecken, loslassen**, dann erneut versuchen.

Ohne Browser: `knobos-<Version>-full.bin` vom neuesten [Release](https://github.com/OpenKnobDisplay/KnobOS/releases) mit
`esptool` aufspielen (löscht WLAN und Einstellungen):

```bash
esptool --chip esp32p4 write-flash 0 knobos-<Version>-full.bin
```

## 2. WLAN einrichten

1. Das Display zeigt einen **QR-Code**: Das Gerät hat einen eigenen Hotspot geöffnet.
2. QR-Code mit der Handykamera scannen und verbinden. Öffnet sich die Einrichtungsseite nicht von selbst, zeigt
   das Display einen zweiten QR-Code mit der Adresse.
3. Heimnetz wählen, Passwort eingeben, **Verbinden**.

Findet das Gerät sein WLAN später nicht mehr, öffnet sich die Einrichtung nach etwa 12 Sekunden von selbst.
Von Hand: Einstellungen → WLAN.

## 3. Apps einrichten

- **SoKnob** sucht die Lautsprecher selbst. Spotify verbinden:
  [Anleitung von SoKnob](https://github.com/OpenKnobDisplay/SoKnob/blob/main/docs/de/installation.md#3-spotify-optional).
- **HomeKnob** findet den Adapter selbst und zeigt einen Code zum Koppeln:
  [Anleitung von HomeKnob](https://github.com/OpenKnobDisplay/HomeKnob/blob/main/docs/de/installation.md#3-mit-dem-adapter-koppeln).

Wer von SoKnob oder HomeKnob wechselt und beim Installieren nicht löscht, behält WLAN, Einstellungen und
Anmeldungen.

## Updates

Einstellungen → **Update** antippen sucht nach einer neuen Version, erneutes Antippen installiert sie. Am Akku
geht das erst ab 30 % Ladung. Über USB: wie bei der Installation, aber ohne „Gerät löschen“; WLAN und
Einstellungen bleiben.

## Zurücksetzen

Einstellungen → **Werkseinstellungen** → zweimal tippen löscht WLAN, Einstellungen und Anmeldungen.

## Probleme

| Problem | Lösung |
|---|---|
| Netz fehlt in der Liste | Es sendet nur im 5-GHz-Band oder ist zu weit weg. |
| Gerät reagiert nicht | Gehäusetaste halten → „Neu starten“. Sehr lang halten (6 s) schaltet hart aus. |
