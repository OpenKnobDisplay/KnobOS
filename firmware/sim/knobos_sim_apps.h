/* SPDX-FileCopyrightText: 2026 KnobOS contributors
 * SPDX-License-Identifier: Apache-2.0
 */
/**
 * knobos_sim_apps.h – Tabelle der Apps im Simulator.
 *
 * Die Tabelle (knobos_sim_apps.c) erzeugt cmake/apps.cmake beim Konfigurieren aus der App-Liste
 * (apps.txt). Je App: ihr Modul und optional ihre Haken für den Simulator (Optionen, Start, Demo), z. B.
 * sok_module und sok_sim_hooks bei SoKnob.
 */
#pragma once

#include "knob_sim.h"

typedef struct {
    const ui_module_t *(*module)(void);
    void (*hooks)(knob_sim_app_t *app); /* NULL = keine eigenen Optionen */
} knobos_sim_app_t;

extern const knobos_sim_app_t KNOBOS_SIM_APPS[];
extern const int KNOBOS_SIM_APP_COUNT;
