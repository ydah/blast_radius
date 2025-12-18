# frozen_string_literal: true

require 'json'

module BlastRadius
  module Formatters
    class JsonFormatter < Base
      # Format dependency tree as JSON
      # @param root_node [Node] root node of dependency tree
      # @return [String] JSON representation
      def format(root_node)
        JSON.pretty_generate(node_to_hash(root_node))
      end

      private

      def node_to_hash(node)
        hash = {
          'model' => node.model_name
        }

        unless node.root?
          hash['association'] = node.association_name.to_s
          hash['type'] = node.association_type.to_s
          hash['dependent'] = node.dependent_type.to_s
          hash['through'] = node.through.to_s if node.through
          hash['polymorphic'] = node.polymorphic if node.polymorphic
        end

        hash['children'] = node.children.map { |child| node_to_hash(child) } unless node.children.empty?

        hash
      end
    end
  end
end
