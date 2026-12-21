# main – Einstieg der Firmware KnobOS (app_main).
idf_component_register(
  SRCS main.c
  REQUIRES waveshare_esp32p4_knob knobcore soknob_ui soknob_sonos soknob_app
  PRIV_REQUIRES esp_app_format)
