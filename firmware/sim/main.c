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

#include <stdlib.h>
#include <string.h>

/* --extra-apps N: leere Platzhalter-Apps (nur Name und Initialen), um die App-Auswahl mit mehr Apps zu
 * prüfen. Die Namen sind erfunden. */
static const ui_module_t DUMMY[] = {{.name = "Licht"}, {.name = "Heizung"}, {.name = "Wetter"},
                                    {.name = "Kalender"}, {.name = "Timer"}, {.name = "Notizen"}};
static int s_extra;
static int (*s_sok_arg)(int argc, char **argv, int i);

static int app_arg(int argc, char **argv, int i)
{
    if (!strcmp(argv[i], "--extra-apps") && i + 1 < argc) {
        s_extra = atoi(argv[i + 1]);
        s_extra = s_extra < 0 ? 0 : s_extra > 6 ? 6 : s_extra;
        return 2;
    }
    return s_sok_arg(argc, argv, i);
}

int main(int argc, char **argv)
{
    sk_http_set_version(KNOBOS_VERSION);
    knob_sim_app_t app = {.product = "KnobOS", .config_dir = "knobos"};
    sok_sim_hooks(&app); /* Optionen und Start von SoKnob */
    s_sok_arg = app.arg;
    app.arg = app_arg;
    /* Optionen vorab nach --extra-apps durchsuchen: die Apps stehen fest, bevor der Rahmen startet */
    for (int i = 1; i + 1 < argc; i++)
        if (!strcmp(argv[i], "--extra-apps")) app_arg(argc, argv, i);
    static const ui_module_t *apps[1 + 6];
    int n = 0;
    apps[n++] = sok_module();
    for (int i = 0; i < s_extra; i++) apps[n++] = &DUMMY[i];
    ui_apps_set_splash("Knob", "OS"); /* Startbild mit Wortmarke */
    app.module = ui_apps_module(apps, n);
    return knob_sim_run(argc, argv, &app);
}
