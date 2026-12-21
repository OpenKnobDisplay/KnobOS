/* SPDX-FileCopyrightText: 2026 KnobOS contributors
 * SPDX-License-Identifier: Apache-2.0
 */
/**
 * main.c – KnobOS im PC-Simulator.
 *
 * Fenster, Eingaben und Fotos liefert KnobCore (knob_sim.h), Optionen und Start von SoKnob dessen
 * sok_sim.h (--ip, --room, --write, --demo …). Statt eines App-Moduls läuft der Umschalter (ui_apps.h).
 */
#include "knob_sim.h"
#include "sk_http.h"
#include "sok_app.h"
#include "sok_sim.h"
#include "ui_apps.h"

int main(int argc, char **argv)
{
    sk_http_set_version(KNOBOS_VERSION);
    static const ui_module_t *apps[1];
    apps[0] = sok_module();
    knob_sim_app_t app = {.product = "KnobOS", .config_dir = "knobos"};
    sok_sim_hooks(&app); /* Optionen und Start von SoKnob */
    app.module = ui_apps_module(apps, 1);
    return knob_sim_run(argc, argv, &app);
}
