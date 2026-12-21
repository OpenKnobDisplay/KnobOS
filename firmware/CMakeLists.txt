# KnobOS – ESP-IDF-Projekt für den Waveshare ESP32-P4 Knob mit mehreren Apps
#
#   source ~/.espressif/tools/activate_idf_v6.1.1.sh
#   idf.py -C firmware build
#   idf.py -C firmware -p /dev/cu.usbmodem… -b 921600 flash
#
# KnobCore (Board und Kern) und die Apps (SoKnob) kommen über den Komponenten-Manager von GitHub
# (main/idf_component.yml, Stand in dependencies.lock). sim/ ist das PC-Projekt (Simulator).
#
# Lokal an den Bausteinen entwickeln: Umgebungsvariablen auf die Arbeitskopien setzen; dann wird nichts
# von dort geladen.
#   KNOBCORE_PATH=~/…/KnobCore   SOKNOB_PATH=~/…/SoKnob

cmake_minimum_required(VERSION 3.16)

find_program(KNOBOS_CCACHE ccache)
if(KNOBOS_CCACHE)
  set(CCACHE_ENABLE 1)
endif()

include("${CMAKE_CURRENT_LIST_DIR}/cmake/version.cmake")
sk_firmware_version(PROJECT_VER)
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${CMAKE_CURRENT_LIST_DIR}/version.txt")

set(EXTRA_COMPONENT_DIRS "")
if(DEFINED ENV{KNOBCORE_PATH})
  list(APPEND EXTRA_COMPONENT_DIRS "$ENV{KNOBCORE_PATH}/knobcore" "$ENV{KNOBCORE_PATH}/boards/waveshare_esp32p4_knob"
       "$ENV{KNOBCORE_PATH}/components/esp-extconn")
  message(STATUS "KnobCore lokal: $ENV{KNOBCORE_PATH}")
endif()
# SoKnob: der Komponenten-Manager lädt es nur, wenn keine Arbeitskopie angegeben ist (Bedingung in
# main/idf_component.yml; er läuft als Unterprozess und sieht diese Variable)
if(DEFINED ENV{SOKNOB_PATH})
  set(_sok "$ENV{SOKNOB_PATH}/firmware/components")
  list(APPEND EXTRA_COMPONENT_DIRS "${_sok}/soknob_ui" "${_sok}/soknob_sonos" "${_sok}/soknob_app")
  set(ENV{KNOBOS_SOKNOB_GIT} 0)
  message(STATUS "SoKnob lokal: $ENV{SOKNOB_PATH}")
else()
  set(ENV{KNOBOS_SOKNOB_GIT} 1)
endif()
# Übersetzungen: KnobCore sammelt die Ordner lang/ aller Komponenten von selbst ein (z. B. soknob_ui/lang)

include($ENV{IDF_PATH}/tools/cmake/project.cmake)
project(knobos)

if(TARGET lvgl_docoder_lib)
  target_link_libraries(lvgl_docoder_lib PRIVATE idf::esp_driver_ppa)
endif()
