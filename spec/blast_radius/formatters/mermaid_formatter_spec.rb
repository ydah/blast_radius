# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BlastRadius::Formatters::MermaidFormatter do
  let(:formatter) { described_class.new }
  let(:tree_builder) { BlastRadius::DependencyTree.new }

  describe '#format' do
    context 'with simple tree' do
      it 'generates Mermaid graph syntax' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to start_with('graph TD')
        expect(output).to include('User -->')
      end

      it 'includes association names and dependent types' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('posts|destroy')
        expect(output).to include('profile|destroy')
        expect(output).to include('notifications|destroy_async')
      end

      it 'includes target model names in brackets' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('[Post]')
        expect(output).to include('[Profile]')
        expect(output).to include('[Notification]')
      end
    end

    context 'with nested tree' do
      it 'includes nested dependencies' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        # Post -> Comment relationship
        expect(output).to include('comments|destroy')
        expect(output).to include('[Comment]')

        # Post -> Like relationship
        expect(output).to include('likes|delete_all')
        expect(output).to include('[Like]')
      end

      it 'includes deeply nested dependencies' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        # Comment -> Reaction relationship
        expect(output).to include('reactions|destroy')
        expect(output).to include('[Reaction]')
      end
    end

    context 'with different dependent types' do
      it 'shows destroy dependent type' do
        root = tree_builder.build(Post)
        output = formatter.format(root)

        expect(output).to include('comments|destroy')
      end

      it 'shows delete_all dependent type' do
        root = tree_builder.build(Post)
        output = formatter.format(root)

        expect(output).to include('likes|delete_all')
      end

      it 'shows destroy_async dependent type' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('notifications|destroy_async')
      end
    end
  end
end
