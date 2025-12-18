# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BlastRadius::Formatters::HtmlFormatter do
  let(:formatter) { described_class.new }
  let(:tree_builder) { BlastRadius::DependencyTree.new }

  describe '#format' do
    context 'with simple tree' do
      it 'generates valid HTML5' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to start_with('<!DOCTYPE html>')
        expect(output).to include('<html lang="en">')
        expect(output).to include('</html>')
      end

      it 'includes proper structure with viewport' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('<head>')
        expect(output).to include('<body>')
        expect(output).to include('<meta name="viewport"')
        expect(output).to include('<title>')
      end

      it 'includes embedded CSS styling' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('<style>')
        expect(output).to include('</style>')
        expect(output).to include('--bg-primary')
        expect(output).to include('prefers-color-scheme: dark')
      end

      it 'includes root model in graph data' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('const graphData =')
        expect(output).to include('"name":"User"')
      end

      it 'includes JavaScript for interactive graph' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('<script>')
        expect(output).to include('BlastRadiusGraph')
        expect(output).to include('DOMContentLoaded')
      end

      it 'includes SVG container for graph' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('<svg id="graph-svg">')
      end

      it 'includes sidebar with summary' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('<div class="sidebar">')
        expect(output).to include('Summary')
        expect(output).to include('Total Models')
      end
    end

    context 'with graph data structure' do
      it 'includes nodes for all models' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('"name":"User"')
        expect(output).to include('"name":"Post"')
        expect(output).to include('"name":"Profile"')
      end

      it 'includes edges with associations' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('"from":"User"')
        expect(output).to include('"to":"Post"')
        expect(output).to include('"association":"posts"')
      end

      it 'includes dependent types in edges' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('"dependent":"destroy"')
        expect(output).to include('"dependent":"destroy_async"')
      end
    end

    context 'with different dependent types' do
      it 'includes legend for different types' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('destroy')
        expect(output).to include('delete_all')
        expect(output).to include('destroy_async')
      end

      it 'includes color classes for dependent types' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('badge-destroy')
        expect(output).to include('badge-delete-all')
        expect(output).to include('badge-destroy-async')
      end
    end

    context 'with interactive features' do
      it 'includes control buttons' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('id="reset-btn"')
        expect(output).to include('id="fit-btn"')
        expect(output).to include('id="export-btn"')
      end

      it 'includes event handling code' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('addEventListener')
        expect(output).to include('updateHeatmap')
      end

      it 'includes heatmap calculation logic' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('calculateCascadePaths')
        expect(output).to include('depth')
      end
    end

    context 'with layout options' do
      it 'includes force layout logic' do
        root = tree_builder.build(User)
        output = formatter.format(root)

        expect(output).to include('applyForceLayout')
        expect(output).to include('repulsion')
        expect(output).to include('attraction')
      end
    end
  end
end
