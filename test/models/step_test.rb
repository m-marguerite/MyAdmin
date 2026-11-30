require "test_helper"

class StepTest < ActiveSupport::TestCase
  test "a step needs a checklist" do
    step = Step.new(description: "Remplir le formulaire")

    assert_not step.valid?
  end

  test "toggle! switches checked from false to true and back" do
    step = steps(:fill_form) # checked: false in the fixture

    step.toggle!(:checked)
    assert step.reload.checked

    step.toggle!(:checked)
    assert_not step.reload.checked
  end
end
