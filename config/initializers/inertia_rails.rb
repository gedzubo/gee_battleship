InertiaRails.configure do |config|
  # When a deploy changes the built files, open pages reload to pick them up.
  # Worked out once, at boot: ViteRuby.digest changes the working directory, which
  # raises an error when two requests do it at the same time.
  config.version = ViteRuby.digest

  # Follow the current Inertia defaults.
  config.always_include_errors_hash = true
  config.use_script_element_for_initial_page = true
  config.use_data_inertia_head_attribute = true
end
