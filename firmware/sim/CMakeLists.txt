# KnobOS – PC-Simulator (LVGL + SDL2) mit App-Auswahl, App „Einstellungen“ und den Apps aus apps.txt
#
#   cmake -S firmware/sim -B firmware/sim/build -G Ninja && cmake --build firmware/sim/build
#   firmware/sim/build/knobos_sim
#
# Lokal an den Bausteinen: KNOBCORE_PATH, SOKNOB_PATH und HOMEKNOB_PATH auf die Arbeitskopien setzen.
# Andere Auswahl als apps.txt: -DKNOBOS_APPS="soknob" oder KNOBOS_APPS=soknob in der Umgebung.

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
include("${FW_DIR}/cmake/deps.cmake") # KnobCore und die Apps aus apps.txt (KNOBOS_SIM_LIBS)

include("${FW_DIR}/cmake/version.cmake")
sk_firmware_version(KNOBOS_SIM_VERSION)

add_executable(knobos_sim main.c "${CMAKE_BINARY_DIR}/knobos_sim_apps.c")
target_include_directories(knobos_sim PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(knobos_sim PRIVATE ${KNOBOS_SIM_LIBS} knob_sim lvgl m pthread)
target_compile_definitions(knobos_sim PRIVATE KNOBOS_VERSION="${KNOBOS_SIM_VERSION}")
