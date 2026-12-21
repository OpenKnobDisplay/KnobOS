# deps.cmake – KnobCore und SoKnob für PC-Builds (Simulator) von GitHub holen.
#
# Auf dem Gerät macht das der Komponenten-Manager (main/idf_component.yml). Am PC lädt CMake die Repos
# beim ersten Konfigurieren in den Build-Ordner (_deps/…). Arbeitskopien statt GitHub: Umgebungsvariablen
# KNOBCORE_PATH und SOKNOB_PATH setzen.
include_guard(GLOBAL)

include(FetchContent)
if(DEFINED ENV{SOKNOB_PATH} AND NOT FETCHCONTENT_SOURCE_DIR_SOKNOB)
  set(FETCHCONTENT_SOURCE_DIR_SOKNOB "$ENV{SOKNOB_PATH}")
endif()
set(SOKNOB_GIT_TAG "main" CACHE STRING "Stand von SoKnob (Zweig oder Tag)")
# Nur holen, nicht einbinden: SoKnob ist selbst ein Projekt; gebraucht wird sim/soknob.cmake
FetchContent_Declare(soknob
  GIT_REPOSITORY https://github.com/timo-g/SoKnob.git
  GIT_TAG ${SOKNOB_GIT_TAG}
  GIT_SHALLOW TRUE
  SOURCE_SUBDIR do-not-add)
FetchContent_MakeAvailable(soknob)
set(SOKNOB_DIR "${soknob_SOURCE_DIR}")
message(STATUS "SoKnob: ${SOKNOB_DIR}")

# Übersetzungen der Apps (vor dem Kern setzen, er führt sie mit seinen zusammen)
set(KNOB_APP_LANG_DIR "${SOKNOB_DIR}/firmware/lang")

# KnobCore wie in SoKnob (dieselbe Datei, damit beide denselben Stand und dieselben Optionen nutzen)
include("${SOKNOB_DIR}/firmware/cmake/knobcore.cmake")
