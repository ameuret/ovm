require "ovm"

RSpec.describe OVM::Vault do
  describe "#name" do
    it "is the last segment of the path" do
      vault = described_class.new(id: "d5bde267a73050f4", path: "/home/arnaud/over/theWorld")
      given("the vault path is /home/arnaud/over/theWorld", -> { vault.path == "/home/arnaud/over/theWorld" })

      expect(vault.name).to eq("theWorld")
    end

    it "ignores a trailing slash" do
      vault = described_class.new(id: "d5bde267a73050f4", path: "/home/arnaud/over/theWorld/")

      expect(vault.name).to eq("theWorld")
    end
  end

  describe "#open?" do
    it "is false by default" do
      vault = described_class.new(id: "d5bde267a73050f4", path: "/vaults/A")

      expect(vault.open?).to be(false)
    end

    it "is true when the vault was opened with open: true" do
      vault = described_class.new(id: "d5bde267a73050f4", path: "/vaults/A", open: true)
      given("the vault has open: true", -> { vault.open? })

      expect(vault.open?).to be(true)
    end
  end

  describe ".name_conflicts" do
    let(:logbook_a) { described_class.new(id: "5e17bc59c346d2d2", path: "/x/ratCanvasLab/logbook") }
    let(:logbook_b) { described_class.new(id: "5e0916286a5ac58e", path: "/y/iosHealthData/logbook") }
    let(:unique) { described_class.new(id: "185770aa4803c890", path: "/z/Mitako") }

    it "returns only the names used by more than one vault" do
      given("two vaults are named logbook", -> { [logbook_a, logbook_b].map(&:name) == %w[logbook logbook] })

      expect(described_class.name_conflicts([logbook_a, logbook_b, unique])).to eq("logbook" => [logbook_a, logbook_b])
    end

    it "is empty when all names are unique" do
      given("all vault names are unique", -> { [logbook_a, unique].map(&:name).uniq.size == 2 })

      expect(described_class.name_conflicts([logbook_a, unique])).to be_empty
    end
  end
end
