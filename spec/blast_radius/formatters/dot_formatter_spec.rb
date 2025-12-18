# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BlastRadius::Formatters::DotFormatter do
  let(:formatter) { described_class.new }
  let(:tree_builder) { BlastRadius::DependencyTree.new }

  describe '#format' do
    context 'with simple tree' do
      it 'generates valid DOT syntax' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to start_with('digraph blast_radius {')
        expect(output).to end_with('}')
      end

      it 'includes graph configuration' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('rankdir=LR')
        expect(output).to include('node [shape=box]')
      end

      it 'includes nodes' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('"User"')
        expect(output).to include('"Post"')
        expect(output).to include('"Profile"')
        expect(output).to include('"Notification"')
      end

      it 'includes edges with labels' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('"User" -> "Post"')
        expect(output).to include('label="posts\\ndestroy"')
        expect(output).to include('label="profile\\ndestroy"')
        expect(output).to include('label="notifications\\ndestroy_async"')
      end
    end

    context 'with nested tree' do
      it 'includes nested dependencies' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('"Post" -> "Comment"')
        expect(output).to include('label="comments\\ndestroy"')
        expect(output).to include('"Post" -> "Like"')
        expect(output).to include('label="likes\\ndelete_all"')
      end

      it 'includes deeply nested dependencies' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('"Comment" -> "Reaction"')
        expect(output).to include('label="reactions\\ndestroy"')
      end
    end

    context 'with different dependent types' do
      it 'shows destroy dependent type' do
        root = tree_builder.build(Post)
        output = formatter.format(root)

        expect(output).to include('label="comments\\ndestroy"')
      end

      it 'shows delete_all dependent type' do
        root = tree_builder.build(Post)
        output = formatter.format(root)

        expect(output).to include('label="likes\\ndelete_all"')
      end

      it 'shows destroy_async dependent type' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('label="notifications\\ndestroy_async"')
      end
    end
  end
end
