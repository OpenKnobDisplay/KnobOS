/* SPDX-FileCopyrightText: 2026 KnobOS contributors
 * SPDX-License-Identifier: Apache-2.0
 */
/**
 * knobos_apps.h – Tabelle der Apps auf dem Gerät.
 *
 * Die Tabelle (knobos_apps.c) erzeugt cmake/apps.cmake beim Konfigurieren aus der App-Liste (apps.txt),
 * in deren Reihenfolge. Jeder Eintrag ist die Funktion einer App, die sie für knob_start() beschreibt:
 * Name, Modul, Start und Haken für WLAN-Wechsel (bei SoKnob sok_knob_app aus sok_start.h).
 */
#pragma once

#include "knob_main.h"

typedef const knob_app_t *(*knobos_app_fn)(void);

extern const knobos_app_fn KNOBOS_APPS[];
extern const int KNOBOS_APP_COUNT;
