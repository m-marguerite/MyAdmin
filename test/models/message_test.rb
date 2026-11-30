require "test_helper"

class MessageTest < ActiveSupport::TestCase
  test "a message needs a procedure" do
    message = Message.new(role: "user", content: "Bonjour")

    assert_not message.valid?
  end

  test "a message with a procedure is valid" do
    message = Message.new(role: "user", content: "Bonjour", procedure: procedures(:taxes))

    assert message.valid?
  end
end
