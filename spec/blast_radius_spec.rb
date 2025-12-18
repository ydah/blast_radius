# frozen_string_literal: true

require 'spec_helper'
require_relative 'support/active_record'

RSpec.describe BlastRadius do
  it 'has a version number' do
    expect(BlastRadius::VERSION).not_to be nil
  end

  describe '.configuration' do
    it 'returns configuration instance' do
      expect(BlastRadius.configuration).to be_a(BlastRadius::Configuration)
    end
  end

  describe '.configure' do
    it 'allows configuration via block' do
      BlastRadius.configure do |config|
        config.max_depth = 5
        config.colorize = false
      end

      expect(BlastRadius.configuration.max_depth).to eq(5)
      expect(BlastRadius.configuration.colorize).to be false
    end
  end

  describe '.analyze' do
    it 'analyzes a model and returns dependency tree' do
      root_node = BlastRadius.analyze(User)

      expect(root_node).to be_a(BlastRadius::Node)
      expect(root_node.model_class).to eq(User)
    end

    it 'accepts options' do
      root_node = BlastRadius.analyze(User, max_depth: 1)

      expect(root_node.children).not_to be_empty
      root_node.children.each do |child|
        expect(child.children).to be_empty
      end
    end
  end
end
