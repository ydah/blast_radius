# frozen_string_literal: true

module BlastRadius
  class Node
    attr_reader :model_class, :association_name, :dependent_type,
                :association_type, :children, :parent, :depth,
                :through, :polymorphic

    def initialize(model_class, options = {})
      @model_class = model_class
      @association_name = options[:association_name]
      @dependent_type = options[:dependent_type]
      @association_type = options[:association_type]
      @through = options[:through]
      @polymorphic = options[:polymorphic] || false
      @parent = options[:parent]
      @depth = options[:depth] || 0
      @children = []
    end

    def add_child(child_node)
      @children << child_node
    end

    # Check if this node creates a circular reference
    # @return [Boolean] true if circular reference detected
    def circular_reference?
      ancestors.any? { |ancestor| ancestor.model_class == @model_class }
    end

    # Get all ancestor nodes
    # @return [Array<Node>] array of ancestor nodes
    def ancestors
      return [] unless @parent

      [@parent] + @parent.ancestors
    end

    # Get model name as string
    # @return [String] model class name
    def model_name
      @model_class.name
    end

    # Check if this is the root node
    # @return [Boolean] true if root node
    def root?
      @parent.nil?
    end

    # Check if this is a leaf node
    # @return [Boolean] true if leaf node
    def leaf?
      @children.empty?
    end

    # Get the path from root to this node
    # @return [Array<String>] array of model names
    def path
      return [model_name] if root?

      @parent.path + [model_name]
    end
  end
end
