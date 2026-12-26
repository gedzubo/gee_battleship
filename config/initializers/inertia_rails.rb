InertiaRails.configure do |config|
  # When the built files change, open pages reload to pick them up.
  config.version = -> { ViteRuby.digest }

  # Follow the current Inertia defaults.
  config.always_include_errors_hash = true
  config.use_script_element_for_initial_page = true
  config.use_data_inertia_head_attribute = true
end
