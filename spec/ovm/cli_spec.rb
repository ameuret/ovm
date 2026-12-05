require "ovm"
require "stringio"

RSpec.describe OVM::CLI do
  def run(argv)
    out = StringIO.new
    err = StringIO.new
    status = described_class.run(argv, out: out, err: err)
    [status, out.string, err.string]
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
      it "prints usage to stderr and exits with a non-zero status" do
        status, out, err = run([])
        given("usage was printed to stderr", -> { err.include?("Usage: ovm") })

        expect(status).to eq(described_class::EX_USAGE)
        expect(status).not_to eq(0)
        expect(out).to be_empty
        expect(err).to include("Usage: ovm")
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
        status, _, err = run(["frobnicate"])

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
