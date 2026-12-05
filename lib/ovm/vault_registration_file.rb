require "etc"
require "json"
require_relative "vault"

module OVM
  # Locates and reads the obsidian.json file holding the vaults registered
  # in the Obsidian GUI.
  module VaultRegistrationFile
    # Raised when the registration file cannot be interpreted.
    class MalformedError < StandardError; end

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

    # Reads the registration file and returns its vaults as Vault objects.
    def self.load(path: self.path)
      vaults_from(parse(path), path)
    end

    def self.parse(path)
      JSON.parse(File.read(path))
    rescue JSON::ParserError => error
      raise MalformedError, "#{path}: invalid JSON (#{error.message})"
    end

    def self.vaults_from(document, path)
      entries = document.is_a?(Hash) ? document["vaults"] : nil
      unless entries.is_a?(Hash)
        raise MalformedError, "#{path}: expected a JSON object with a \"vaults\" object"
      end

      entries.map { |id, entry| build_vault(id, entry, path) }
    end

    def self.build_vault(id, entry, path)
      raise MalformedError, "#{path}: invalid vault id #{id.inspect}" unless valid_id?(id)
      vault_path = entry.is_a?(Hash) ? entry["path"] : nil
      raise MalformedError, "#{path}: vault #{id} has no \"path\" string" unless vault_path.is_a?(String)

      Vault.new(id: id, path: vault_path, open: entry["open"] == true)
    end

    def self.valid_id?(id)
      id.is_a?(String) && id.match?(Vault::ID_FORMAT)
    end
  end
end
