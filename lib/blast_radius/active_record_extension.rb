# frozen_string_literal: true

module BlastRadius
  module ActiveRecordExtension
    module ClassMethods
      # Analyze the blast radius for this model class
      #
      # @param options [Hash] options
      #   - :format [Symbol] output format (:text, :mermaid, :json, :dot, :html)
      #   - :max_depth [Integer] maximum depth
      #   - :include_nullify [Boolean] include nullify associations
      #   - :include_restrict [Boolean] include restrict associations
      # @return [String] formatted dependency tree
      def blast_radius(options = {})
        format = options.delete(:format) || BlastRadius.configuration.default_format
        tree = BlastRadius.analyze(self, options)

        formatter = formatter_for(format)
        formatter.format(tree)
      end

      private

      def formatter_for(format)
        case format
        when :text
          BlastRadius::Formatters::TextFormatter.new
        when :mermaid
          BlastRadius::Formatters::MermaidFormatter.new
        when :json
          BlastRadius::Formatters::JsonFormatter.new
        when :dot
          BlastRadius::Formatters::DotFormatter.new
        when :html
          BlastRadius::Formatters::HtmlFormatter.new
        else
          raise ArgumentError, "Unknown format: #{format}"
        end
      end
    end

    module InstanceMethods
      # Calculate the blast radius impact for this specific record
      #
      # @param options [Hash] options (same as ImpactCalculator#calculate)
      # @return [Hash] hash of model names to record counts
      def blast_radius_impact(options = {})
        calculator = BlastRadius::ImpactCalculator.new
        calculator.calculate(self, options)
      end

      # Perform a dry run to see what would be deleted
      #
      # @param options [Hash] options (same as ImpactCalculator#dry_run)
      # @return [Hash] detailed impact information
      def blast_radius_dry_run(options = {})
        calculator = BlastRadius::ImpactCalculator.new
        calculator.dry_run(self, options)
      end
    end
  end
end
