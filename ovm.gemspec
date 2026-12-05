require_relative "lib/ovm/version"

Gem::Specification.new do |spec|
  spec.name = "ovm"
  spec.version = OVM::VERSION
  spec.authors = ["Arnaud Meuret"]
  spec.email = ["arnaud@meuret.net"]

  spec.summary = "Obsidian Vault Manager CLI"
  spec.description = "The missing CLI counterpart to the Obsidian GUI \"Manage vaults...\" window."
  spec.homepage = "https://github.com/ameuret/ovm"
  spec.license = "Unlicense"
  spec.required_ruby_version = ">= 3.4"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir.glob("{exe,lib}/**/*", base: __dir__).select { |f| File.file?(File.join(__dir__, f)) } +
    %w[LICENSE README.md ovm.gemspec]
  spec.bindir = "exe"
  spec.executables = ["ovm"]
  spec.require_paths = ["lib"]
end
