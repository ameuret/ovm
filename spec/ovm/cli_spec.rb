require "ovm"
require "stringio"

RSpec.describe OVM::CLI do
  def run(argv, **kwargs)
    out = StringIO.new
    err = StringIO.new
    status = described_class.run(argv, out: out, err: err, **kwargs)
    [status, out.string, err.string]
  end

  def fixture(name)
    File.expand_path("../fixtures/#{name}", __dir__)
  end

  describe ".run" do
    context "with --help" do
      it "prints usage to stdout and exits 0" do
        status, out, err = run(["--help"])
        given("usage was printed to stdout", -> { out.include?("Usage: ovm") })

        expect(status).to eq(0)
        expect(out).to include("Usage: ovm")
        expect(out).to include("--help")
        expect(out).to include("--version")
        expect(out).to include("lists the vaults")
        expect(err).to be_empty
      end

      it "is also available as -h" do
        status, out, = run(["-h"])

        expect(status).to eq(0)
        expect(out).to include("Usage: ovm")
      end
    end

    context "with --version" do
      it "prints the version to stdout and exits 0" do
        status, out, err = run(["--version"])
        given("the version was printed to stdout", -> { out.include?(OVM::VERSION) })

        expect(status).to eq(0)
        expect(out).to include("ovm #{OVM::VERSION}")
        expect(err).to be_empty
      end

      it "is also available as -V" do
        status, out, = run(["-V"])

        expect(status).to eq(0)
        expect(out).to include(OVM::VERSION)
      end
    end

    context "with no arguments" do
      it "lists the registered vaults on stdout and exits 0" do
        status, out, err = run([], file_path: fixture("obsidian.json"))
        given("the vaults were listed on stdout", -> { out.include?("theWorld") && out.include?("Mitako") })

        expect(status).to eq(0)
        expect(out).to include("theWorld  /home/arnaud/over/theWorld  (open)")
        expect(out).to include("Mitako  /home/arnaud/T1000/Mitako")
        expect(err).to be_empty
      end

      context "when vault names conflict" do
        it "lists the vaults, points the conflicts out on stderr and exits with EX_DATAERR" do
          status, out, err = run([], file_path: fixture("obsidian_conflicting.json"))
          given("the conflict was reported on stderr", -> { err.include?("logbook") })

          expect(status).to eq(described_class::EX_DATAERR)
          expect(out).to include("logbook  /home/arnaud/projects/ratCanvasLab/logbook")
          expect(out).to include("logbook  /home/arnaud/projects/iosHealthData/logbook")
          expect(err).to include("conflicting vault names")
          expect(err).to include("logbook")
          expect(err).to include("/home/arnaud/projects/ratCanvasLab/logbook")
          expect(err).to include("/home/arnaud/projects/iosHealthData/logbook")
        end
      end

      context "when the registration file does not exist" do
        it "reports it on stderr and exits with EX_NOINPUT" do
          status, out, err = run([], file_path: fixture("missing.json"))
          given("the file is missing", -> { !File.exist?(fixture("missing.json")) })

          expect(status).to eq(described_class::EX_NOINPUT)
          expect(out).to be_empty
          expect(err).to include("cannot open")
        end
      end

      context "when the registration file is malformed" do
        it "reports it on stderr and exits with EX_DATAERR" do
          status, _, err = run([], file_path: fixture("obsidian_invalid_json.json"))

          expect(status).to eq(described_class::EX_DATAERR)
          expect(err).to include("invalid JSON")
        end
      end
    end

    context "with an unknown option" do
      it "reports the error on stderr and exits with EX_USAGE" do
        status, out, err = run(["--frobnicate"])
        given("the error was reported on stderr", -> { err.include?("--frobnicate") })

        expect(status).to eq(described_class::EX_USAGE)
        expect(out).to be_empty
        expect(err).to include("--frobnicate")
        expect(err).to include("ovm --help")
      end
    end

    context "with an unexpected argument" do
      it "reports the error on stderr and exits with EX_USAGE" do
        status, _, err = run(["frobnicate"], file_path: fixture("obsidian.json"))

        expect(status).to eq(described_class::EX_USAGE)
        expect(err).to include("frobnicate")
        expect(err).to include("ovm --help")
      end
    end

    context "when --help follows --" do
      it "treats --help as an unexpected argument" do
        status, _, err = run(["--", "--help"])

        expect(status).to eq(described_class::EX_USAGE)
        expect(err).to include("--help")
      end
    end
  end
end
