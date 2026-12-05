module OVM
  # A vault registered in the obsidian.json registration file.
  class Vault
    # Vault ids are 16 random lower-case hex characters.
    ID_FORMAT = /\A[0-9a-f]{16}\z/

    attr_reader :id, :path

    def initialize(id:, path:, open: false)
      @id = id
      @path = path
      @open = open
    end

    # The vault name is the last segment of its path, matching what the
    # obsidian CLI uses.
    def name
      File.basename(path)
    end

    def open?
      @open
    end

    # Groups the vaults sharing a name: { name => [vault, ...] }, keeping
    # only the names used by more than one vault.
    def self.name_conflicts(vaults)
      vaults.group_by(&:name).select { |_name, group| group.size > 1 }
    end
  end
end
