# frozen_string_literal: true

module BlastRadius
  module Formatters
    class Base
      def initialize(configuration = nil)
        @configuration = configuration || BlastRadius.configuration
      end

      # Format the dependency tree
      # @param root_node [Node] root node of dependency tree
      # @return [String] formatted output
      def format(root_node)
        raise NotImplementedError, 'Subclasses must implement #format'
      end

      protected

      def colorize?
        @configuration.colorize
      end

      def color_for(dependent_type)
        @configuration.colors[dependent_type] || :default
      end
    end
  end
end
