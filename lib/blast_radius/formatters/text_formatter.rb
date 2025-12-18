# frozen_string_literal: true

module BlastRadius
  module Formatters
    class TextFormatter < Base
      TREE_BRANCH = '├── '
      TREE_LAST = '└── '
      TREE_VERTICAL = '│   '
      TREE_SPACE = '    '

      # Format dependency tree as ASCII tree
      # @param root_node [Node] root node of dependency tree
      # @return [String] ASCII tree representation
      def format(root_node)
        lines = [root_node.model_name]
        format_children(root_node.children, '', lines)
        lines.join("\n")
      end

      private

      def format_children(children, prefix, lines)
        children.each_with_index do |child, index|
          is_last = (index == children.size - 1)
          lines << format_node(child, prefix, is_last)

          unless child.children.empty?
            new_prefix = prefix + (is_last ? TREE_SPACE : TREE_VERTICAL)
            format_children(child.children, new_prefix, lines)
          end
        end
      end

      def format_node(node, prefix, is_last)
        branch = is_last ? TREE_LAST : TREE_BRANCH
        dependent_label = "[#{node.dependent_type}]"
        association_label = "#{node.association_name} (#{node.model_name})"

        "#{prefix}#{branch}#{dependent_label} #{association_label}"
      end
    end
  end
end
