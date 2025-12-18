# frozen_string_literal: true

require 'spec_helper'
require_relative '../support/active_record'

RSpec.describe BlastRadius::Node do
  describe '#initialize' do
    it 'creates a node with model class' do
      node = described_class.new(User)
      expect(node.model_class).to eq(User)
      expect(node.depth).to eq(0)
    end

    it 'creates a node with options' do
      parent = described_class.new(User)
      node = described_class.new(
        Post,
        association_name: :posts,
        dependent_type: :destroy,
        association_type: :has_many,
        parent: parent,
        depth: 1
      )

      expect(node.association_name).to eq(:posts)
      expect(node.dependent_type).to eq(:destroy)
      expect(node.association_type).to eq(:has_many)
      expect(node.parent).to eq(parent)
      expect(node.depth).to eq(1)
    end
  end

  describe '#add_child' do
    it 'adds a child node' do
      parent = described_class.new(User)
      child = described_class.new(Post, parent: parent)

      parent.add_child(child)

      expect(parent.children).to include(child)
      expect(parent.children.size).to eq(1)
    end
  end

  describe '#circular_reference?' do
    it 'returns false when no circular reference' do
      root = described_class.new(User)
      child = described_class.new(Post, parent: root)

      expect(child.circular_reference?).to be false
    end

    it 'returns true when circular reference exists' do
      root = described_class.new(User)
      child1 = described_class.new(Post, parent: root)
      child2 = described_class.new(User, parent: child1)

      expect(child2.circular_reference?).to be true
    end
  end

  describe '#ancestors' do
    it 'returns empty array for root node' do
      root = described_class.new(User)
      expect(root.ancestors).to eq([])
    end

    it 'returns all ancestors' do
      root = described_class.new(User)
      child1 = described_class.new(Post, parent: root)
      child2 = described_class.new(Comment, parent: child1)

      expect(child2.ancestors).to eq([child1, root])
    end
  end

  describe '#model_name' do
    it 'returns model class name as string' do
      node = described_class.new(User)
      expect(node.model_name).to eq('User')
    end
  end

  describe '#root?' do
    it 'returns true for root node' do
      root = described_class.new(User)
      expect(root.root?).to be true
    end

    it 'returns false for child node' do
      root = described_class.new(User)
      child = described_class.new(Post, parent: root)
      expect(child.root?).to be false
    end
  end

  describe '#leaf?' do
    it 'returns true for node without children' do
      node = described_class.new(User)
      expect(node.leaf?).to be true
    end

    it 'returns false for node with children' do
      parent = described_class.new(User)
      child = described_class.new(Post, parent: parent)
      parent.add_child(child)

      expect(parent.leaf?).to be false
    end
  end

  describe '#path' do
    it 'returns single element array for root' do
      root = described_class.new(User)
      expect(root.path).to eq(['User'])
    end

    it 'returns path from root to node' do
      root = described_class.new(User)
      child1 = described_class.new(Post, parent: root)
      child2 = described_class.new(Comment, parent: child1)

      expect(child2.path).to eq(%w[User Post Comment])
    end
  end
end
