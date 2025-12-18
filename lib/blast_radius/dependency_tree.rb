# frozen_string_literal: true

module BlastRadius
  class DependencyTree
    def initialize(configuration = nil)
      @configuration = configuration || BlastRadius.configuration
      @analyzer = Analyzer.new
    end

    # Build dependency tree from a root model
    #
    # @param root_model [Class] root ActiveRecord model class
    # @param options [Hash] options
    #   - :max_depth [Integer] maximum depth (default: from configuration)
    #   - :include_nullify [Boolean] include nullify associations (default: from configuration)
    #   - :include_restrict [Boolean] include restrict associations (default: from configuration)
    # @return [Node] root node of dependency tree
    def build(root_model, options = {})
      max_depth = options[:max_depth] || @configuration.max_depth
      include_nullify = options.fetch(:include_nullify, @configuration.include_nullify)
      include_restrict = options.fetch(:include_restrict, @configuration.include_restrict)

      root_node = Node.new(root_model, depth: 0)
      build_tree(root_node, max_depth, include_nullify, include_restrict)
      root_node
    end

    private

    def build_tree(node, max_depth, include_nullify, include_restrict)
      return if node.depth >= max_depth
      return if node.circular_reference?

      associations = @analyzer.analyze(node.model_class)
      associations = filter_associations(associations, include_nullify, include_restrict)

      associations.each do |assoc|
        next if excluded_model?(assoc[:class_name])
        next if assoc[:polymorphic] # Skip polymorphic associations for now

        begin
          associated_class = assoc[:class_name].constantize
        rescue NameError
          # Skip if class doesn't exist
          next
        end

        child_node = Node.new(
          associated_class,
          association_name: assoc[:name],
          dependent_type: assoc[:dependent],
          association_type: assoc[:type],
          through: assoc[:through],
          polymorphic: assoc[:polymorphic],
          parent: node,
          depth: node.depth + 1
        )

        node.add_child(child_node)
        build_tree(child_node, max_depth, include_nullify, include_restrict)
      end
    end

    def filter_associations(associations, include_nullify, include_restrict)
      associations.select do |assoc|
        dependent = assoc[:dependent]

        case dependent
        when :destroy, :delete_all, :destroy_async
          true
        when :nullify
          include_nullify
        when :restrict_with_exception, :restrict_with_error
          include_restrict
        else
          false
        end
      end
    end

    def excluded_model?(model_name)
      @configuration.exclude_models.any? do |pattern|
        pattern.is_a?(Regexp) ? pattern.match?(model_name) : pattern == model_name
      end
    end
  end
end
