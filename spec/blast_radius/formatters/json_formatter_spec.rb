# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BlastRadius::Formatters::JsonFormatter do
  let(:formatter) { described_class.new }
  let(:tree_builder) { BlastRadius::DependencyTree.new }

  describe '#format' do
    context 'with simple tree' do
      it 'generates valid JSON' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect { JSON.parse(output) }.not_to raise_error
      end

      it 'includes root model name' do
        root = tree_builder.build(User)
        output = formatter.format(root)
        parsed = JSON.parse(output)

        expect(parsed['model']).to eq('User')
      end

      it 'includes association information' do
        root = tree_builder.build(User)
        output = formatter.format(root)
        parsed = JSON.parse(output)

        posts_assoc = parsed['children'].find { |c| c['association'] == 'posts' }
        expect(posts_assoc).to be_present
        expect(posts_assoc['model']).to eq('Post')
        expect(posts_assoc['type']).to eq('has_many')
        expect(posts_assoc['dependent']).to eq('destroy')
      end
    end

    context 'with nested tree' do
      it 'includes nested dependencies' do
        root = tree_builder.build(User)
        output = formatter.format(root)
        parsed = JSON.parse(output)

        posts_assoc = parsed['children'].find { |c| c['association'] == 'posts' }
        expect(posts_assoc['children']).to be_present

        comments_assoc = posts_assoc['children'].find { |c| c['association'] == 'comments' }
        expect(comments_assoc).to be_present
        expect(comments_assoc['model']).to eq('Comment')
      end

      it 'includes deeply nested dependencies' do
        root = tree_builder.build(User)
        output = formatter.format(root)
        parsed = JSON.parse(output)

        posts_assoc = parsed['children'].find { |c| c['association'] == 'posts' }
        comments_assoc = posts_assoc['children'].find { |c| c['association'] == 'comments' }
        reactions_assoc = comments_assoc['children'].find { |c| c['association'] == 'reactions' }

        expect(reactions_assoc).to be_present
        expect(reactions_assoc['model']).to eq('Reaction')
        expect(reactions_assoc['dependent']).to eq('destroy')
      end
    end

    context 'with different dependent types' do
      it 'shows destroy dependent type' do
        root = tree_builder.build(Post)
        output = formatter.format(root)
        parsed = JSON.parse(output)

        comments_assoc = parsed['children'].find { |c| c['association'] == 'comments' }
        expect(comments_assoc['dependent']).to eq('destroy')
      end

      it 'shows delete_all dependent type' do
        root = tree_builder.build(Post)
        output = formatter.format(root)
        parsed = JSON.parse(output)

        likes_assoc = parsed['children'].find { |c| c['association'] == 'likes' }
        expect(likes_assoc['dependent']).to eq('delete_all')
      end

      it 'shows destroy_async dependent type' do
        root = tree_builder.build(User)
        output = formatter.format(root)
        parsed = JSON.parse(output)

        notifications_assoc = parsed['children'].find { |c| c['association'] == 'notifications' }
        expect(notifications_assoc['dependent']).to eq('destroy_async')
      end
    end
  end
end
