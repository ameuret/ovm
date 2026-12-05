require "ovm"

RSpec.describe "OVM::VERSION" do
  it "is defined" do
    given("the OVM module defines a VERSION constant", -> { OVM.const_defined?(:VERSION) })

    expect(OVM::VERSION).to be_a(String)
  end

  it "follows Semantic Versioning (MAJOR.MINOR.PATCH)" do
    given("a VERSION constant is defined", -> { OVM.const_defined?(:VERSION) })

    expect(OVM::VERSION).to match(/\A\d+\.\d+\.\d+\z/)
  end
end
