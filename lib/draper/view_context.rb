# frozen_string_literal: true

module Draper
  module ViewContext
    module_function

    # Sets the current view context.
    def current=(view_context)
      RequestStore.store[:current_view_context] = view_context
    end

    # Returns the current view context
    def current
      RequestStore.store.fetch(:current_view_context) { build! }
    end

    # Builds a new view context and sets it as the current view context.
    def build!
      # send because we want to return the ViewContext returned from #current=
      send :current=, build
    end

    # Builds a new view context for usage in tests. See {test_strategy} for
    # details of how the view context is built.
    def build
      build_strategy.call
    end

    # Not memoized: a non-main Ractor cannot write a class-level instance
    # variable. The default is built once, below, and shared.
    def build_strategy
      @build_strategy || DEFAULT_BUILD_STRATEGY
    end

    # Returns the current controller.
    def controller
      RequestStore.store[:current_controller]
    end

    # Sets the current controller. Clears view context when we are setting
    # different controller.
    def controller=(controller)
      clear! if RequestStore.store[:current_controller] != controller
      RequestStore.store[:current_controller] = controller
    end

    # Clears the saved controller and view context.
    def clear!
      RequestStore.store.delete :current_controller
      RequestStore.store.delete :current_view_context
    end

    # The strategy in use until another one is set. Frozen all the way down so
    # that every Ractor can read it; JRuby and TruffleRuby have no Ractor.
    DEFAULT_BUILD_STRATEGY = Draper::ViewContext::BuildStrategy::Full.new.then do |strategy|
      defined?(Ractor) ? Ractor.make_shareable(strategy) : strategy.freeze
    end

  end
end
