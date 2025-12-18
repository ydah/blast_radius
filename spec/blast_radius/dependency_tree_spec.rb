# frozen_string_literal: true

require 'spec_helper'
require_relative '../support/active_record'

RSpec.describe BlastRadius::DependencyTree do
  let(:tree_builder) { described_class.new }

  describe '#build' do
    context 'with User model' do
      let(:root_node) { tree_builder.build(User) }

      it 'creates root node for User' do
        expect(root_node.model_class).to eq(User)
        expect(root_node.depth).to eq(0)
      end

      it 'includes posts as child' do
        posts_child = root_node.children.find { |c| c.association_name == :posts }
        expect(posts_child).not_to be_nil
        expect(posts_child.model_class).to eq(Post)
        expect(posts_child.dependent_type).to eq(:destroy)
      end

      it 'includes nested dependencies' do
        posts_child = root_node.children.find { |c| c.association_name == :posts }
        comments_child = posts_child.children.find { |c| c.association_name == :comments }

        expect(comments_child).not_to be_nil
        expect(comments_child.model_class).to eq(Comment)
      end

      it 'includes deeply nested dependencies' do
        posts_child = root_node.children.find { |c| c.association_name == :posts }
        comments_child = posts_child.children.find { |c| c.association_name == :comments }
        reactions_child = comments_child.children.find { |c| c.association_name == :reactions }

        expect(reactions_child).not_to be_nil
        expect(reactions_child.model_class).to eq(Reaction)
      end
    end

    context 'with max_depth option' do
      it 'respects max_depth limit' do
        root_node = tree_builder.build(User, max_depth: 1)

        expect(root_node.depth).to eq(0)
        expect(root_node.children).not_to be_empty

        root_node.children.each do |child|
          expect(child.depth).to eq(1)
          expect(child.children).to be_empty
        end
      end

      it 'builds deeper tree with higher max_depth' do
        root_node = tree_builder.build(User, max_depth: 3)

        posts_child = root_node.children.find { |c| c.association_name == :posts }
        expect(posts_child.children).not_to be_empty

        comments_child = posts_child.children.find { |c| c.association_name == :comments }
        expect(comments_child.children).not_to be_empty
      end
    end

    context 'with different dependent types' do
      it 'includes destroy associations' do
        root_node = tree_builder.build(User)
        posts_child = root_node.children.find { |c| c.association_name == :posts }

        expect(posts_child.dependent_type).to eq(:destroy)
      end

      it 'includes delete_all associations' do
        root_node = tree_builder.build(Post)
        likes_child = root_node.children.find { |c| c.association_name == :likes }

        expect(likes_child.dependent_type).to eq(:delete_all)
      end

      it 'includes destroy_async associations' do
        root_node = tree_builder.build(User)
        notifications_child = root_node.children.find { |c| c.association_name == :notifications }

        expect(notifications_child.dependent_type).to eq(:destroy_async)
      end
    end
  end
end
