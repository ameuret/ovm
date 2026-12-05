require "ovm"

RSpec.describe OVM::VaultRegistrationFile do
  describe ".path" do
    around do |example|
      original_env = ENV.to_hash
      example.run
    ensure
      ENV.replace(original_env)
    end

    before do
      allow(Etc).to receive(:uname).and_return({sysname: sysname})
    end

    context "on Linux" do
      let(:sysname) { "Linux" }

      it "returns $XDG_CONFIG_HOME/obsidian/obsidian.json" do
        ENV["XDG_CONFIG_HOME"] = "/home/test/xdg-config"
        given("XDG_CONFIG_HOME is set", -> { ENV["XDG_CONFIG_HOME"] == "/home/test/xdg-config" })

        expect(described_class.path).to eq(File.join("/home/test/xdg-config", "obsidian", "obsidian.json"))
      end

      context "when XDG_CONFIG_HOME is not set" do
        it "falls back to ~/.config/obsidian/obsidian.json" do
          ENV.delete("XDG_CONFIG_HOME")
          given("XDG_CONFIG_HOME is unset", -> { !ENV.key?("XDG_CONFIG_HOME") })

          expect(described_class.path).to eq(File.expand_path("~/.config/obsidian/obsidian.json"))
        end
      end

      context "when XDG_CONFIG_HOME is empty" do
        it "falls back to ~/.config/obsidian/obsidian.json" do
          ENV["XDG_CONFIG_HOME"] = ""
          given("XDG_CONFIG_HOME is empty", -> { ENV["XDG_CONFIG_HOME"].empty? })

          expect(described_class.path).to eq(File.expand_path("~/.config/obsidian/obsidian.json"))
        end
      end
    end

    context "on macOS" do
      let(:sysname) { "Darwin" }

      it "returns ~/Library/Application Support/obsidian/obsidian.json" do
        given("the platform reported by Etc.uname is Darwin", -> { Etc.uname[:sysname] == "Darwin" })

        expect(described_class.path).to eq(File.expand_path("~/Library/Application Support/obsidian/obsidian.json"))
      end
    end

    context "on Windows" do
      let(:sysname) { "Windows_NT" }

      it "returns %APPDATA%/Obsidian/obsidian.json" do
        ENV["APPDATA"] = 'C:\Users\test\AppData\Roaming'
        given("APPDATA is set", -> { ENV["APPDATA"] == 'C:\Users\test\AppData\Roaming' })

        expect(described_class.path).to eq(File.join(ENV.fetch("APPDATA"), "Obsidian", "obsidian.json"))
      end
    end

    context "on an unsupported platform" do
      let(:sysname) { "FreeBSD" }

      it "raises NotImplementedError" do
        given("the platform reported by Etc.uname is unsupported", -> { Etc.uname[:sysname] == "FreeBSD" })

        expect { described_class.path }.to raise_error(NotImplementedError, /FreeBSD/)
      end
    end
  end

  describe ".load" do
    def fixture(name)
      File.expand_path("../fixtures/#{name}", __dir__)
    end

    it "returns one Vault per entry of the \"vaults\" object" do
      vaults = described_class.load(path: fixture("obsidian.json"))
      given("the fixture holds two vaults", -> { vaults.size == 2 })

      expect(vaults.map(&:id)).to contain_exactly("d5bde267a73050f4", "185770aa4803c890")
      expect(vaults.map(&:name)).to contain_exactly("theWorld", "Mitako")
    end

    it "maps \"open\": true to open? and defaults to not open" do
      vaults = described_class.load(path: fixture("obsidian.json")).to_h { |v| [v.id, v] }
      given("d5bde267a73050f4 has open: true and 185770aa4803c890 has no open key", -> {
        vaults["d5bde267a73050f4"].open? && !vaults["185770aa4803c890"].open?
      })

      expect(vaults["d5bde267a73050f4"].open?).to be(true)
      expect(vaults["185770aa4803c890"].open?).to be(false)
    end

    context "when the file does not exist" do
      it "raises Errno::ENOENT" do
        given("the path points to no file", -> { !File.exist?(fixture("missing.json")) })

        expect { described_class.load(path: fixture("missing.json")) }.to raise_error(Errno::ENOENT)
      end
    end

    context "when the file is not valid JSON" do
      it "raises MalformedError" do
        given("the fixture is not valid JSON", -> { fixture("obsidian_invalid_json.json").end_with?("invalid_json.json") })

        expect { described_class.load(path: fixture("obsidian_invalid_json.json")) }
          .to raise_error(OVM::VaultRegistrationFile::MalformedError, /invalid JSON/)
      end
    end

    context "when the top-level \"vaults\" key is missing" do
      it "raises MalformedError" do
        expect { described_class.load(path: fixture("obsidian_no_vaults.json")) }
          .to raise_error(OVM::VaultRegistrationFile::MalformedError, /vaults/)
      end
    end

    context "when a vault id is not 16 lower-case hex characters" do
      it "raises MalformedError" do
        expect { described_class.load(path: fixture("obsidian_bad_id.json")) }
          .to raise_error(OVM::VaultRegistrationFile::MalformedError, /not-a-hex-id/)
      end
    end

    context "when a vault entry has no path" do
      it "raises MalformedError" do
        expect { described_class.load(path: fixture("obsidian_no_path.json")) }
          .to raise_error(OVM::VaultRegistrationFile::MalformedError, /path/)
      end
    end
  end
end
