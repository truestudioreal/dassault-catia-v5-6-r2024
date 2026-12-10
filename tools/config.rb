# Runtime configuration loader for Dassault Catia V5 6 R2024.
#
# Reads settings from %LOCALAPPDATA%/Dassault Catia V5 6 R2024/config.json and returns
# a Settings struct. Falls back to compiled defaults on any I/O or parse
# failure.

require "json"
require "pathname"

module DassaultCatiaV5
  CONFIG_DIR     = "Dassault Catia V5 6 R2024".freeze
  CONFIG_FILE    = "config.json".freeze
  SCHEMA_VERSION = 1

  Settings = Struct.new(
    :auto_update, :telemetry, :ui_scale,
    :log_level, :max_log_bytes, :update_channel,
    keyword_init: true,
  )

  def self.defaults
    Settings.new(
      auto_update:    true,
      telemetry:      false,
      ui_scale:       1.0,
      log_level:      "info",
      max_log_bytes:  1048576,
      update_channel: "stable",
    )
  end

  def self.config_path
    base = ENV["LOCALAPPDATA"] || Dir.home
    Pathname.new(base).join(CONFIG_DIR, CONFIG_FILE)
  end

  def self.load
    raw = config_path.read
    data = JSON.parse(raw, symbolize_names: true)
    settings = defaults
    data.each { |k, v| settings[k] = v if settings.members.include?(k) }
    settings
  rescue Errno::ENOENT, JSON::ParserError
    defaults
  end

  def self.save(settings)
    p = config_path
    p.dirname.mkpath
    p.write(JSON.pretty_generate(settings.to_h))
  end
end
