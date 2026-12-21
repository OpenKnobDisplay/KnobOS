/* SPDX-FileCopyrightText: 2026 KnobOS contributors
 * SPDX-License-Identifier: Apache-2.0
 */
/**
 * main.c – Einstieg der Firmware KnobOS auf dem ESP32-P4.
 *
 * Wie bei einer einzelnen App startet das Board von KnobCore alles (knob_start). Statt eines App-Moduls
 * bekommt es den Umschalter (ui_apps.h): Er zeigt die App-Auswahl und die App „Einstellungen“ und gibt
 * Takt und Eingaben an die App vorn weiter. Neue App: Modul in APPS eintragen und ihren Start unten
 * aufrufen.
 */
#include "esp_app_desc.h"
#include "knob_main.h"
#include "sk_http.h"
#include "sk_ota.h"
#include "sk_sonos_task.h"
#include "sok_app.h"
#include "sok_start.h"
#include "ui_apps.h"

static void before_ui(void)
{
    sok_before_ui();
}

static void start_apps(void)
{
    sok_start(); /* SoKnob: Sonos-Task */
}

void app_main(void)
{
    sk_http_set_version(esp_app_get_description()->version);
    sk_ota_set_user_agent(sk_http_user_agent());
    static const ui_module_t *apps[1];
    apps[0] = sok_module();
    ui_apps_set_splash("Knob", "OS"); /* Startbild mit Wortmarke (nur „OS“ kräftig) */
    const knob_app_t app = {
        .product = "KnobOS",
        .hostname = "knobos",               /* knobos-<MAC> im Router */
        .module = ui_apps_module(apps, 1),  /* App-Auswahl, Einstellungen und die Apps */
        .before_ui = before_ui,
        .start = start_apps,
        .net_online = sk_sonos_set_online,
        .roam_grace = sk_sonos_net_grace,
    };
    knob_start(&app);
}
