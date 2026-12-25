# deps.cmake – KnobCore und die gewählten Apps für PC-Builds (Simulator) von GitHub holen.
#
# Auf dem Gerät macht das der Komponenten-Manager (main/idf_component.yml). Am PC lädt CMake die Repos
# beim ersten Konfigurieren in den Build-Ordner (_deps/…). Arbeitskopien statt GitHub: Umgebungsvariablen
# KNOBCORE_PATH bzw. die der App (z. B. SOKNOB_PATH, siehe cmake/apps.cmake) setzen.
include_guard(GLOBAL)

include(FetchContent)
# Fester Stand von KnobCore; immer derselbe wie in main/idf_component.yml
set(KNOBCORE_GIT_TAG "v0.3.0")
if(DEFINED ENV{KNOBCORE_PATH} AND NOT FETCHCONTENT_SOURCE_DIR_KNOBCORE)
  set(FETCHCONTENT_SOURCE_DIR_KNOBCORE "$ENV{KNOBCORE_PATH}")
endif()
FetchContent_Declare(knobcore
  GIT_REPOSITORY https://github.com/OpenKnobDisplay/KnobCore.git
  GIT_TAG ${KNOBCORE_GIT_TAG}
  GIT_SHALLOW TRUE
  SOURCE_SUBDIR knobcore)
FetchContent_MakeAvailable(knobcore)
set(KNOBCORE_DIR "${knobcore_SOURCE_DIR}")
message(STATUS "KnobCore: ${KNOBCORE_DIR}")

# Apps aus der App-Liste: laden, einbinden, Tabelle erzeugen (cmake/apps.cmake)
include("${CMAKE_CURRENT_LIST_DIR}/apps.cmake")
knobos_apps_sim("${CMAKE_BINARY_DIR}/knobos_sim_apps.c")
