ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Fake answer object: the real RubyLLM response also has a #content method
    FakeResponse = Struct.new(:content)

    # Fake chat object that copies the RubyLLM methods used in the app
    class FakeChat
      def initialize(answers)
        @answers = answers # list of answers shared by all fake chats
      end

      # The app replays the history of messages: we just ignore it
      def add_message(**)
        self
      end

      # The app sets a system prompt: we ignore it and return the chat
      def with_instructions(_prompt)
        self
      end

      # Each question returns the next answer of the list
      def ask(_question)
        FakeResponse.new(@answers.shift)
      end
    end

    # Replaces RubyLLM.chat so the tests never call OpenAI (no cost, no internet).
    # Usage: fake_llm_answers("first answer", "second answer")
    def fake_llm_answers(*answers)
      # Keep the real method aside so we can put it back after the test
      @real_llm_chat = RubyLLM.method(:chat)
      fake_chat = FakeChat.new(answers)
      RubyLLM.define_singleton_method(:chat) { |*| fake_chat }
    end

    # After each test, put back the real RubyLLM.chat method (if we replaced it)
    teardown do
      RubyLLM.define_singleton_method(:chat, @real_llm_chat) if @real_llm_chat
    end
  end
end

module ActionDispatch
  class IntegrationTest
    # Gives us the Devise helper "sign_in user" in controller tests
    include Devise::Test::IntegrationHelpers
  end
end
