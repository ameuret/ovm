require "optparse"
require_relative "version"

module OVM
  # The `ovm` command-line interface, following the Unix/POSIX CLI
  # conventions at https://clig.dev: `--help` and `--version` write to
  # stdout and exit 0, usage errors write to stderr and exit non-zero.
  class CLI
    # Exit status for command-line usage errors (sysexits.h EX_USAGE).
    EX_USAGE = 64

    DESCRIPTION = <<~TEXT
      Obsidian Vault Manager - the missing CLI counterpart to the Obsidian
      GUI "Manage vaults..." window.
    TEXT

    BANNER = "Usage: ovm [OPTIONS]\n\n#{DESCRIPTION}\nOptions:"

    def self.run(argv, out: $stdout, err: $stderr)
      new(out: out, err: err).run(argv)
    end

    def initialize(out: $stdout, err: $stderr)
      @out = out
      @err = err
    end

    def run(argv)
      catch(:done) { parse_and_dispatch(argv) }
    rescue OptionParser::ParseError => error
      usage_error(error.message)
    end

    private

    def parse_and_dispatch(argv)
      parser = option_parser
      parser.parse!(argv)
      argv.empty? ? print_usage_to_stderr(parser) : usage_error("unexpected argument: #{argv.first}")
    end

    def option_parser
      OptionParser.new(BANNER) do |parser|
        parser.on("-h", "--help", "Show this help and exit") { throw :done, print_help(parser) }
        parser.on("-V", "--version", "Show the version and exit") { throw :done, print_version }
      end
    end

    def print_help(parser)
      @out.puts parser.help
      0
    end

    def print_version
      @out.puts "ovm #{OVM::VERSION}"
      0
    end

    def print_usage_to_stderr(parser)
      @err.puts parser.help
      EX_USAGE
    end

    def usage_error(message)
      @err.puts "ovm: #{message}"
      @err.puts "Try 'ovm --help' for more information."
      EX_USAGE
    end
  end
end
