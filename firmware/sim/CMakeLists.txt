# KnobOS – PC-Simulator (LVGL + SDL2) mit App-Auswahl, App „Einstellungen“ und SoKnob
#
#   cmake -S firmware/sim -B firmware/sim/build -G Ninja && cmake --build firmware/sim/build
#   firmware/sim/build/knobos_sim
#
# Lokal an den Bausteinen: KNOBCORE_PATH und SOKNOB_PATH auf die Arbeitskopien setzen.

cmake_minimum_required(VERSION 3.16)
project(knobos_sim C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Debug CACHE STRING "Build-Typ" FORCE)
endif()

set(FW_DIR "${CMAKE_CURRENT_SOURCE_DIR}/..")

# Kern mit Simulator-Rahmen und LVGL; Übersetzungen der Apps (der Kern bringt seine eigenen mit)
set(KNOB_SIM ON CACHE BOOL "" FORCE)
include("${FW_DIR}/cmake/deps.cmake") # lädt SoKnob und darüber KnobCore
include("${SOKNOB_DIR}/firmware/sim/soknob.cmake") # soknob_sonos, soknob_ui, soknob_sim_app

include("${FW_DIR}/cmake/version.cmake")
sk_firmware_version(KNOBOS_SIM_VERSION)

add_executable(knobos_sim main.c)
target_link_libraries(knobos_sim PRIVATE soknob_sim_app knob_sim soknob_ui lvgl m pthread)
target_compile_definitions(knobos_sim PRIVATE KNOBOS_VERSION="${KNOBOS_SIM_VERSION}")
