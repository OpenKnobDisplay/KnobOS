/* SPDX-FileCopyrightText: 2026 KnobOS contributors
 * SPDX-License-Identifier: Apache-2.0
 */
/**
 * main.c – Einstieg der Firmware KnobOS auf dem ESP32-P4.
 *
 * Wie bei einer einzelnen App startet das Board von KnobCore alles (knob_start). Statt eines App-Moduls
 * bekommt es den Umschalter (ui_apps.h): Er zeigt die App-Auswahl und die App „Einstellungen“ und gibt
 * Takt und Eingaben an die App vorn weiter. Welche Apps es gibt, steht in der App-Liste (apps.txt,
 * knobos_apps.h); hier werden ihre Beschreibungen eingesammelt und Start und WLAN-Haken an alle verteilt.
 */
#include "esp_app_desc.h"
#include "knob_main.h"
#include "knobos_apps.h"
#include "sk_ota.h"
#include "ui_apps.h"

#include <stdio.h>

static const knob_app_t *s_apps[UI_APPS_MAX];
static int s_n;

static void before_ui(void)
{
    for (int i = 0; i < s_n; i++)
        if (s_apps[i]->before_ui) s_apps[i]->before_ui();
}

static void start_apps(void)
{
    for (int i = 0; i < s_n; i++)
        if (s_apps[i]->start) s_apps[i]->start();
}

static void net_online(bool on)
{
    for (int i = 0; i < s_n; i++)
        if (s_apps[i]->net_online) s_apps[i]->net_online(on);
}

static void roam_grace(uint32_t ms)
{
    for (int i = 0; i < s_n; i++)
        if (s_apps[i]->roam_grace) s_apps[i]->roam_grace(ms);
}

void app_main(void)
{
    /* Kennung für Updates: KnobOS selbst (die Apps setzen ihre eigene für ihre Anfragen) */
    static char ua[96];
    snprintf(ua, sizeof ua, "KnobOS/%s (+https://github.com/OpenKnobDisplay/KnobOS)", esp_app_get_description()->version);
    sk_ota_set_user_agent(ua);

    static const ui_module_t *mods[UI_APPS_MAX];
    for (int i = 0; i < KNOBOS_APP_COUNT && s_n < UI_APPS_MAX; i++) {
        const knob_app_t *a = KNOBOS_APPS[i]();
        if (!a || !a->module) continue;
        s_apps[s_n] = a;
        mods[s_n++] = a->module;
    }
    ui_apps_set_splash("Knob", "OS"); /* Startbild mit Wortmarke (nur „OS“ kräftig) */
    const knob_app_t app = {
        .product = "KnobOS",
        .hostname = "knobos",                 /* knobos-<MAC> im Router */
        .module = ui_apps_module(mods, s_n),  /* App-Auswahl, Einstellungen und die Apps */
        .before_ui = before_ui,
        .start = start_apps,
        .net_online = net_online,
        .roam_grace = roam_grace,
    };
    knob_start(&app);
}
