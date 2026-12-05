require "optparse"
require_relative "version"
require_relative "vault"
require_relative "vault_registration_file"

module OVM
  # The `ovm` command-line interface, following the Unix/POSIX CLI
  # conventions at https://clig.dev: `--help` and `--version` write to
  # stdout and exit 0, usage errors write to stderr and exit non-zero.
  class CLI
    # Exit status for command-line usage errors (sysexits.h EX_USAGE).
    EX_USAGE = 64
    # Exit status for input data errors: a malformed registration file or
    # conflicting vault names (sysexits.h EX_DATAERR).
    EX_DATAERR = 65
    # Exit status when the registration file cannot be opened
    # (sysexits.h EX_NOINPUT).
    EX_NOINPUT = 66

    DESCRIPTION = <<~TEXT
      Obsidian Vault Manager - the missing CLI counterpart to the Obsidian
      GUI "Manage vaults..." window.
    TEXT

    BANNER = "Usage: ovm [OPTIONS]\n\n#{DESCRIPTION}\n" \
      "With no options, lists the vaults registered in the Obsidian\n" \
      "registration file (obsidian.json).\n\nOptions:"

    def self.run(argv, out: $stdout, err: $stderr, file_path: VaultRegistrationFile.path)
      new(out: out, err: err, file_path: file_path).run(argv)
    end

    def initialize(out: $stdout, err: $stderr, file_path: VaultRegistrationFile.path)
      @out = out
      @err = err
      @file_path = file_path
    end

    def run(argv)
      catch(:done) { parse_and_dispatch(argv) }
    rescue OptionParser::ParseError => error
      usage_error(error.message)
    rescue Errno::ENOENT
      no_input_error
    rescue VaultRegistrationFile::MalformedError => error
      malformed_error(error)
    end

    private

    def parse_and_dispatch(argv)
      parser = option_parser
      parser.parse!(argv)
      return usage_error("unexpected argument: #{argv.first}") if argv.any?

      list_vaults
    end

    def option_parser
      OptionParser.new(BANNER) do |parser|
        parser.on("-h", "--help", "Show this help and exit") { throw :done, print_help(parser) }
        parser.on("-V", "--version", "Show the version and exit") { throw :done, print_version }
      end
    end

    def list_vaults
      vaults = VaultRegistrationFile.load(path: @file_path)
      vaults.each { |vault| print_vault(vault) }
      conflicts = Vault.name_conflicts(vaults)
      conflicts.empty? ? 0 : report_name_conflicts(conflicts)
    end

    def print_vault(vault)
      marker = vault.open? ? "  (open)" : ""
      @out.puts "#{vault.name}  #{vault.path}#{marker}"
    end

    def report_name_conflicts(conflicts)
      @err.puts "ovm: conflicting vault names:"
      conflicts.each do |name, group|
        @err.puts "  #{name.inspect} is used by #{group.size} vaults:"
        group.each { |vault| @err.puts "    #{vault.path}" }
      end
      EX_DATAERR
    end

    def print_help(parser)
      @out.puts parser.help
      0
    end

    def print_version
      @out.puts "ovm #{OVM::VERSION}"
      0
    end

    def no_input_error
      @err.puts "ovm: cannot open #{@file_path}: no such file or directory"
      EX_NOINPUT
    end

    def malformed_error(error)
      @err.puts "ovm: #{error.message}"
      EX_DATAERR
    end

    def usage_error(message)
      @err.puts "ovm: #{message}"
      @err.puts "Try 'ovm --help' for more information."
      EX_USAGE
    end
  end
end
