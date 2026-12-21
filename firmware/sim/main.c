/* SPDX-FileCopyrightText: 2026 KnobOS contributors
 * SPDX-License-Identifier: Apache-2.0
 */
/**
 * main.c – KnobOS im PC-Simulator.
 *
 * Fenster, Eingaben und Fotos liefert KnobCore (knob_sim.h). Die Apps kommen aus der App-Liste
 * (apps.txt, knobos_sim_apps.h); jede trägt ihre Haken (Optionen, Start, Demo) in eine eigene
 * knob_sim_app_t ein, hier werden sie an alle verteilt. Statt eines App-Moduls läuft der Umschalter
 * (ui_apps.h).
 */
#include "knob_sim.h"
#include "knobos_sim_apps.h"
#include "ui_apps.h"

#include <stdlib.h>
#include <string.h>

/* --extra-apps N: leere Platzhalter-Apps (nur Name und Initialen), um die App-Auswahl mit mehr Apps zu
 * prüfen. Die Namen sind erfunden. */
static const ui_module_t DUMMY[] = {{.name = "Licht"}, {.name = "Heizung"}, {.name = "Wetter"},
                                    {.name = "Kalender"}, {.name = "Timer"}, {.name = "Notizen"}};
static int s_extra;

static knob_sim_app_t s_sub[UI_APPS_MAX]; /* Haken je App */
static int s_n;

static int all_arg(int argc, char **argv, int i)
{
    if (!strcmp(argv[i], "--extra-apps") && i + 1 < argc) {
        s_extra = atoi(argv[i + 1]);
        s_extra = s_extra < 0 ? 0 : s_extra > 6 ? 6 : s_extra;
        return 2;
    }
    for (int k = 0; k < s_n; k++) {
        int used = s_sub[k].arg ? s_sub[k].arg(argc, argv, i) : 0;
        if (used) return used;
    }
    return 0;
}

static void all_usage(void)
{
    for (int k = 0; k < s_n; k++)
        if (s_sub[k].usage) s_sub[k].usage();
}

static void all_start(const char *dir)
{
    for (int k = 0; k < s_n; k++)
        if (s_sub[k].start) s_sub[k].start(dir);
}

static void all_config(ui_config_t *cfg)
{
    for (int k = 0; k < s_n; k++)
        if (s_sub[k].config) s_sub[k].config(cfg);
}

static void all_after_ui(void)
{
    for (int k = 0; k < s_n; k++)
        if (s_sub[k].after_ui) s_sub[k].after_ui();
}

int main(int argc, char **argv)
{
    static const ui_module_t *apps[UI_APPS_MAX];
    int n = 0;
    for (int k = 0; k < KNOBOS_SIM_APP_COUNT && n < UI_APPS_MAX; k++) {
        if (KNOBOS_SIM_APPS[k].hooks) KNOBOS_SIM_APPS[k].hooks(&s_sub[s_n]);
        s_n++;
        apps[n++] = KNOBOS_SIM_APPS[k].module();
    }
    /* Optionen vorab nach --extra-apps durchsuchen: die Apps stehen fest, bevor der Rahmen startet */
    for (int i = 1; i + 1 < argc; i++)
        if (!strcmp(argv[i], "--extra-apps")) all_arg(argc, argv, i);
    for (int i = 0; i < s_extra && n < UI_APPS_MAX; i++) apps[n++] = &DUMMY[i];
    knob_sim_app_t app = {.product = "KnobOS", .config_dir = "knobos", .arg = all_arg, .usage = all_usage,
                          .start = all_start, .config = all_config, .after_ui = all_after_ui};
    ui_apps_set_splash("Knob", "OS"); /* Startbild mit Wortmarke */
    app.module = ui_apps_module(apps, n);
    return knob_sim_run(argc, argv, &app);
}
