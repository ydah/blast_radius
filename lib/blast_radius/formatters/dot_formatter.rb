# frozen_string_literal: true

require 'set'

module BlastRadius
  module Formatters
    class DotFormatter < Base
      # Format dependency tree as Graphviz DOT format
      # @param root_node [Node] root node of dependency tree
      # @return [String] DOT format representation
      def format(root_node)
        @edges = []
        @nodes = Set.new

        # Collect all nodes and edges
        collect_nodes_and_edges(root_node)

        # Build DOT output
        lines = [
          'digraph blast_radius {',
          '  rankdir=LR;',
          '  node [shape=box];',
          ''
        ]

        # Add nodes
        @nodes.each do |node_name|
          lines << %(  "#{node_name}";)
        end

        lines << ''

        # Add edges
        @edges.each do |edge|
          lines << edge
        end

        lines << '}'
        lines.join("\n")
      end

      private

      def collect_nodes_and_edges(node)
        @nodes.add(node.model_name)

        node.children.each do |child|
          @nodes.add(child.model_name)

          # Create edge with label
          label = "#{child.association_name}\\n#{child.dependent_type}"
          edge = %(  "#{node.model_name}" -> "#{child.model_name}" [label="#{label}"];)
          @edges << edge

          # Recursively process children
          collect_nodes_and_edges(child) unless child.children.empty?
        end
      end
    end
  end
end
