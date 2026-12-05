module Given
  def given(description, predicate = nil, &block)
    condition = predicate || block
    raise RSpec::Expectations::ExpectationNotMetError, "Given precondition failed: #{description}" unless condition.call

    true
  end
end
