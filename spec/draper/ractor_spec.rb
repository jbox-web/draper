# frozen_string_literal: true

require 'spec_helper'

# JRuby and TruffleRuby have no Ractor at all; Ractor#value, which these
# examples rely on, came with Ruby 4.0.
ractor_value = defined?(Ractor) && Ractor.method_defined?(:value)

# A non-main Ractor cannot write a class-level instance variable: reading a
# default must therefore never memoize it. Both defaults are forgotten first,
# so that the examples do not depend on what ran before them.
RSpec.describe 'Ractor compatibility', if: ractor_value do # rubocop:disable RSpec/DescribeClass
  around do |example|
    experimental = Warning[:experimental]
    Warning[:experimental] = false
    Draper.default_controller = nil
    view_context = Draper::ViewContext
    view_context.remove_instance_variable(:@build_strategy) if view_context.instance_variable_defined?(:@build_strategy)
    example.run
  ensure
    Warning[:experimental] = experimental
  end

  it 'reads the default controller inside a non-main Ractor' do
    controller = Ractor.new { Draper.default_controller.name }.value

    expect(controller).to eq('ApplicationController')
  end

  it 'reads the default view context build strategy inside a non-main Ractor' do
    strategy = Ractor.new { Draper::ViewContext.build_strategy.class.name }.value

    expect(strategy).to eq('Draper::ViewContext::BuildStrategy::Full')
  end

  it 'reads the version inside a non-main Ractor' do
    version = Ractor.new { Draper::VERSION::STRING }.value

    expect(version).to match(/\A\d+\.\d+\.\d+/)
  end
end
