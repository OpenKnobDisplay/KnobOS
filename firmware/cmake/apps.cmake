# apps.cmake – App-Liste von KnobOS: welche Apps in die Firmware bzw. den Simulator kommen.
#
# Katalog: alle Apps, die KnobOS kennt (unten, knobos_app). Auswahl, in dieser Reihenfolge:
#   1. -DKNOBOS_APPS="a;b" beim Konfigurieren (idf.py -DKNOBOS_APPS=… build)
#   2. Umgebungsvariable KNOBOS_APPS="a,b"
#   3. firmware/apps.txt
# Nicht gewählte Apps werden weder geladen noch gebaut. Aus der Auswahl entsteht beim Konfigurieren eine
# C-Tabelle (knobos_apps.c bzw. knobos_sim_apps.c), die main.c abarbeitet.
#
# Neue App in den Katalog aufnehmen:
#   - knobos_app(...) unten eintragen,
#   - ihre Komponenten in main/idf_component.yml mit der Bedingung "$KNOBOS_APP_<ID> == 1",
#   - die App liefert auf dem Gerät eine Funktion const knob_app_t *f(void) (Beschreibung für knob_start)
#     und im Simulator ihr Modul und optional void hooks(knob_sim_app_t *) (Optionen, Start).
include_guard(GLOBAL)

function(knobos_app id)
  cmake_parse_arguments(A "" "GIT;PATH_ENV;DEVICE;SIM_CMAKE;SIM_HOOKS;MODULE"
                        "COMPONENTS;REQUIRES;HEADERS;SIM_HEADERS;SIM_LIBS" ${ARGN})
  set_property(GLOBAL APPEND PROPERTY KNOBOS_CATALOG ${id})
  foreach(k GIT PATH_ENV DEVICE SIM_CMAKE SIM_HOOKS MODULE COMPONENTS REQUIRES HEADERS SIM_HEADERS SIM_LIBS)
    set_property(GLOBAL PROPERTY KNOBOS_APP_${id}_${k} "${A_${k}}")
  endforeach()
endfunction()

function(knobos_app_get id key out)
  get_property(v GLOBAL PROPERTY KNOBOS_APP_${id}_${key})
  set(${out} "${v}" PARENT_SCOPE)
endfunction()

# ------------------------------------------------------------------ Katalog
#   GIT         Repo der App            PATH_ENV  Umgebungsvariable mit lokaler Arbeitskopie (statt GitHub)
#   COMPONENTS  ESP-IDF-Komponenten (Pfade im Repo)   REQUIRES  davon braucht main
#   HEADERS/DEVICE        Gerät: Header und Funktion, die die App beschreibt (knob_app_t)
#   SIM_CMAKE/SIM_LIBS    Simulator: CMake-Datei der App und ihre Bibliotheken
#   SIM_HEADERS/MODULE/SIM_HOOKS  Simulator: Header, Modul und Haken (Optionen, Start)
knobos_app(soknob
  GIT https://github.com/OpenKnobDisplay/SoKnob.git
  PATH_ENV SOKNOB_PATH
  COMPONENTS firmware/components/soknob_ui firmware/components/soknob_sonos firmware/components/soknob_app
  REQUIRES soknob_app
  HEADERS sok_start.h
  DEVICE sok_knob_app
  SIM_CMAKE firmware/sim/soknob.cmake
  SIM_LIBS soknob_sim_app soknob_ui
  SIM_HEADERS sok_app.h sok_sim.h
  MODULE sok_module
  SIM_HOOKS sok_sim_hooks)

knobos_app(homeknob
  GIT https://github.com/OpenKnobDisplay/HomeKnob.git
  PATH_ENV HOMEKNOB_PATH
  COMPONENTS firmware/components/homeknob_ui firmware/components/homeknob_link firmware/components/homeknob_app
  REQUIRES homeknob_app
  HEADERS hk_start.h
  DEVICE hk_knob_app
  SIM_CMAKE firmware/sim/homeknob.cmake
  SIM_LIBS homeknob_sim_app homeknob_ui
  SIM_HEADERS hk_app.h hk_sim.h
  MODULE hk_module
  SIM_HOOKS hk_sim_hooks)

# ------------------------------------------------------------------ Auswahl
get_property(KNOBOS_CATALOG GLOBAL PROPERTY KNOBOS_CATALOG)
set(_knobos_apps_txt "${CMAKE_CURRENT_LIST_DIR}/../apps.txt")
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${_knobos_apps_txt}")
if(KNOBOS_APPS)
  set(_sel ${KNOBOS_APPS})
  set(_from "-DKNOBOS_APPS")
elseif(DEFINED ENV{KNOBOS_APPS} AND NOT "$ENV{KNOBOS_APPS}" STREQUAL "")
  string(REPLACE "," ";" _sel "$ENV{KNOBOS_APPS}")
  set(_from "Umgebungsvariable KNOBOS_APPS")
else()
  file(STRINGS "${_knobos_apps_txt}" _lines ENCODING UTF-8)
  set(_sel "")
  foreach(l IN LISTS _lines)
    string(REGEX REPLACE "#.*" "" l "${l}")
    string(STRIP "${l}" l)
    if(l)
      list(APPEND _sel "${l}")
    endif()
  endforeach()
  set(_from "apps.txt")
endif()
set(KNOBOS_SELECTED "")
foreach(id IN LISTS _sel)
  string(STRIP "${id}" id)
  string(TOLOWER "${id}" id)
  if(NOT id IN_LIST KNOBOS_CATALOG)
    message(FATAL_ERROR "KnobOS: App „${id}“ (${_from}) ist unbekannt. Bekannt: ${KNOBOS_CATALOG} (cmake/apps.cmake)")
  endif()
  list(APPEND KNOBOS_SELECTED ${id})
endforeach()
list(REMOVE_DUPLICATES KNOBOS_SELECTED)
list(LENGTH KNOBOS_SELECTED _n)
if(_n EQUAL 0)
  message(FATAL_ERROR "KnobOS: keine App gewählt (${_from}).")
endif()
if(_n GREATER 8)
  message(FATAL_ERROR "KnobOS: höchstens 8 Apps (UI_APPS_MAX), gewählt: ${KNOBOS_SELECTED}")
endif()
message(STATUS "KnobOS-Apps (${_from}): ${KNOBOS_SELECTED}")

# Datei nur schreiben, wenn sich der Inhalt ändert (sonst würde bei jedem Konfigurieren neu übersetzt)
function(knobos_write_if_changed file content)
  set(old "")
  if(EXISTS "${file}")
    file(READ "${file}" old)
  endif()
  if(NOT old STREQUAL content)
    file(WRITE "${file}" "${content}")
  endif()
endfunction()

# ------------------------------------------------------------------ Gerät (vor project())
# Setzt für den Komponenten-Manager KNOBOS_APP_<ID> (1 = von GitHub laden), hängt lokale Arbeitskopien
# an EXTRA_COMPONENT_DIRS, gibt main die Abhängigkeiten (KNOBOS_APP_REQUIRES) und erzeugt die Tabelle.
macro(knobos_apps_device out_c)
  set(_req "")
  set(_inc "")
  set(_fns "")
  foreach(id IN LISTS KNOBOS_CATALOG)
    string(TOUPPER "${id}" _ID)
    set(ENV{KNOBOS_APP_${_ID}} 0)
    if(NOT id IN_LIST KNOBOS_SELECTED)
      continue()
    endif()
    knobos_app_get(${id} PATH_ENV _penv)
    knobos_app_get(${id} COMPONENTS _comps)
    if(_penv AND DEFINED ENV{${_penv}})
      foreach(c IN LISTS _comps)
        list(APPEND EXTRA_COMPONENT_DIRS "$ENV{${_penv}}/${c}")
      endforeach()
      message(STATUS "App ${id} lokal: $ENV{${_penv}}")
    else()
      set(ENV{KNOBOS_APP_${_ID}} 1)
    endif()
    knobos_app_get(${id} REQUIRES _r)
    list(APPEND _req ${_r})
  endforeach()
  # Reihenfolge der Tabelle = Reihenfolge der Auswahl
  foreach(id IN LISTS KNOBOS_SELECTED)
    knobos_app_get(${id} HEADERS _h)
    knobos_app_get(${id} DEVICE _f)
    foreach(h IN LISTS _h)
      string(APPEND _inc "#include \"${h}\"\n")
    endforeach()
    string(APPEND _fns "    ${_f}, /* ${id} */\n")
  endforeach()
  # main liest das im ersten Durchlauf von ESP-IDF (eigener Prozess): deshalb als Umgebungsvariable
  string(REPLACE ";" "," _req_csv "${_req}")
  set(ENV{KNOBOS_APP_REQUIRES} "${_req_csv}")
  knobos_write_if_changed("${out_c}" "/* Erzeugt aus der App-Liste (cmake/apps.cmake), nicht von Hand ändern. */
#include \"knobos_apps.h\"
${_inc}
const knobos_app_fn KNOBOS_APPS[] = {
${_fns}};
const int KNOBOS_APP_COUNT = (int)(sizeof KNOBOS_APPS / sizeof KNOBOS_APPS[0]);
")
endmacro()

# ------------------------------------------------------------------ Simulator (nach dem Kern)
# Lädt die gewählten Apps (FetchContent, lokale Arbeitskopie über PATH_ENV), bindet ihre CMake-Datei ein,
# setzt KNOBOS_SIM_LIBS und erzeugt die Tabelle.
macro(knobos_apps_sim out_c)
  include(FetchContent)
  set(KNOBOS_SIM_LIBS "")
  set(_inc "")
  set(_rows "")
  foreach(id IN LISTS KNOBOS_SELECTED)
    string(TOUPPER "${id}" _ID)
    knobos_app_get(${id} GIT _git)
    knobos_app_get(${id} PATH_ENV _penv)
    if(_penv AND DEFINED ENV{${_penv}} AND NOT FETCHCONTENT_SOURCE_DIR_${_ID})
      set(FETCHCONTENT_SOURCE_DIR_${_ID} "$ENV{${_penv}}")
    endif()
    set(KNOBOS_${_ID}_GIT_TAG "main" CACHE STRING "Stand der App ${id} (Zweig oder Tag)")
    # Nur holen, nicht einbinden: die App ist selbst ein Projekt; gebraucht wird ihre SIM_CMAKE
    FetchContent_Declare(${id} GIT_REPOSITORY ${_git} GIT_TAG ${KNOBOS_${_ID}_GIT_TAG} GIT_SHALLOW TRUE
                         SOURCE_SUBDIR do-not-add)
    FetchContent_MakeAvailable(${id})
    message(STATUS "App ${id}: ${${id}_SOURCE_DIR}")
    knobos_app_get(${id} SIM_CMAKE _cm)
    include("${${id}_SOURCE_DIR}/${_cm}")
    knobos_app_get(${id} SIM_LIBS _libs)
    list(APPEND KNOBOS_SIM_LIBS ${_libs})
    knobos_app_get(${id} SIM_HEADERS _h)
    foreach(h IN LISTS _h)
      string(APPEND _inc "#include \"${h}\"\n")
    endforeach()
    knobos_app_get(${id} MODULE _m)
    knobos_app_get(${id} SIM_HOOKS _k)
    if(NOT _k)
      set(_k NULL)
    endif()
    string(APPEND _rows "    {${_m}, ${_k}}, /* ${id} */\n")
  endforeach()
  knobos_write_if_changed("${out_c}" "/* Erzeugt aus der App-Liste (cmake/apps.cmake), nicht von Hand ändern. */
#include \"knobos_sim_apps.h\"
${_inc}
const knobos_sim_app_t KNOBOS_SIM_APPS[] = {
${_rows}};
const int KNOBOS_SIM_APP_COUNT = (int)(sizeof KNOBOS_SIM_APPS / sizeof KNOBOS_SIM_APPS[0]);
")
endmacro()
