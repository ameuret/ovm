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
end
