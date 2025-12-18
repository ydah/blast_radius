# frozen_string_literal: true

require_relative 'blast_radius/version'
require_relative 'blast_radius/configuration'
require_relative 'blast_radius/analyzer'
require_relative 'blast_radius/node'
require_relative 'blast_radius/dependency_tree'
require_relative 'blast_radius/impact_calculator'
require_relative 'blast_radius/formatters/base'
require_relative 'blast_radius/formatters/text_formatter'
require_relative 'blast_radius/formatters/mermaid_formatter'
require_relative 'blast_radius/formatters/json_formatter'
require_relative 'blast_radius/formatters/dot_formatter'
require_relative 'blast_radius/formatters/html_formatter'
require_relative 'blast_radius/active_record_extension'

# Load Railtie if Rails is available
require_relative 'blast_radius/railtie' if defined?(Rails::Railtie)

module BlastRadius
  class Error < StandardError; end

  class << self
    attr_writer :configuration

    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield(configuration)
    end

    def reset_configuration
      @configuration = Configuration.new
    end

    # Analyze a model class and return dependency tree
    # @param model_class [Class] ActiveRecord model class
    # @param options [Hash] options for analysis
    # @return [Node] root node of dependency tree
    def analyze(model_class, options = {})
      tree = DependencyTree.new(configuration)
      tree.build(model_class, options)
    end
  end
end
