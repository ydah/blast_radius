# frozen_string_literal: true

require 'spec_helper'
require_relative '../../support/active_record'

RSpec.describe BlastRadius::Formatters::TextFormatter do
  let(:formatter) { described_class.new }
  let(:tree_builder) { BlastRadius::DependencyTree.new }

  describe '#format' do
    context 'with simple tree' do
      it 'formats User model with dependencies' do
        root_node = tree_builder.build(User, max_depth: 1)
        output = formatter.format(root_node)

        expect(output).to include('User')
        expect(output).to include('[destroy] posts (Post)')
        expect(output).to include('[destroy] profile (Profile)')
      end
    end

    context 'with nested tree' do
      it 'formats nested dependencies with proper indentation' do
        root_node = tree_builder.build(User, max_depth: 2)
        output = formatter.format(root_node)

        expect(output).to include('User')
        expect(output).to include('[destroy] posts (Post)')
        expect(output).to include('[destroy] comments (Comment)')
      end

      it 'uses tree characters for visual hierarchy' do
        root_node = tree_builder.build(User, max_depth: 2)
        output = formatter.format(root_node)

        # Should contain tree branch characters
        expect(output).to match(/├──|└──/)
      end
    end

    context 'with different dependent types' do
      it 'shows destroy dependent type' do
        root_node = tree_builder.build(User, max_depth: 1)
        output = formatter.format(root_node)

        expect(output).to include('[destroy]')
      end

      it 'shows delete_all dependent type' do
        root_node = tree_builder.build(Post, max_depth: 1)
        output = formatter.format(root_node)

        expect(output).to include('[delete_all]')
      end

      it 'shows destroy_async dependent type' do
        root_node = tree_builder.build(User, max_depth: 1)
        output = formatter.format(root_node)

        expect(output).to include('[destroy_async]')
      end
    end
  end
end
