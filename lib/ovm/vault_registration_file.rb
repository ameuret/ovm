require "etc"

module OVM
  # Locates the obsidian.json file holding the vaults registered in the
  # Obsidian GUI.
  module VaultRegistrationFile
    FILENAME = "obsidian.json"
    private_constant :FILENAME

    def self.path(sysname: Etc.uname[:sysname])
      case sysname
      when "Linux"
        File.join(xdg_config_home, "obsidian", FILENAME)
      when "Darwin"
        File.expand_path("~/Library/Application Support/obsidian/#{FILENAME}")
      when /mingw|mswin|cygwin|windows/i
        File.join(ENV.fetch("APPDATA"), "Obsidian", FILENAME)
      else
        raise NotImplementedError, "unsupported platform: #{sysname}"
      end
    end

    def self.xdg_config_home
      configured = ENV["XDG_CONFIG_HOME"]
      return File.expand_path("~/.config") if configured.nil? || configured.empty?

      configured
    end
  end
end
