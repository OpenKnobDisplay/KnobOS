# main – Einstieg der Firmware KnobOS (app_main).
# Die Apps und was main von ihnen braucht, kommen aus der App-Liste (cmake/apps.cmake): die Tabelle
# knobos_apps.c entsteht beim Konfigurieren im Build-Ordner, die Abhängigkeiten stehen in
# KNOBOS_APP_REQUIRES (Umgebungsvariable, weil ESP-IDF diese Datei zuerst in einem eigenen Prozess liest).
string(REPLACE "," ";" knobos_app_requires "$ENV{KNOBOS_APP_REQUIRES}")
idf_component_register(
  SRCS main.c "${CMAKE_BINARY_DIR}/knobos_apps.c"
  INCLUDE_DIRS .
  REQUIRES waveshare_esp32p4_knob knobcore ${knobos_app_requires}
  PRIV_REQUIRES esp_app_format)
