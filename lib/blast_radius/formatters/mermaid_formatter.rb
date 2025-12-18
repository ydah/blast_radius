# frozen_string_literal: true

module BlastRadius
  module Formatters
    class MermaidFormatter < Base
      # Format dependency tree as Mermaid diagram
      # @param root_node [Node] root node of dependency tree
      # @return [String] Mermaid diagram syntax
      def format(root_node)
        @node_counter = 0
        @node_ids = {}
        lines = ['graph TD']

        # Assign ID to root node
        node_id(root_node)

        # Process all nodes
        format_node(root_node, lines)

        lines.join("\n")
      end

      private

      def format_node(node, lines)
        current_id = node_id(node)

        node.children.each do |child|
          child_id = node_id(child)
          association_label = "#{child.association_name}|#{child.dependent_type}"

          # Create edge with label
          lines << "    #{current_id} -->|#{association_label}| #{child_id}[#{child.model_name}]"

          # Recursively process children
          format_node(child, lines) unless child.children.empty?
        end
      end

      def node_id(node)
        @node_ids[node] ||= if node.root?
                              node.model_name
                            else
                              "node#{@node_counter += 1}"
                            end
      end
    end
  end
end
