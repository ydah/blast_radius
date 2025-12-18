# frozen_string_literal: true

module BlastRadius
  class ImpactCalculator
    def initialize(configuration = nil)
      @configuration = configuration || BlastRadius.configuration
    end

    # Calculate the impact of deleting a specific record
    #
    # @param record [ActiveRecord::Base] record to analyze
    # @param options [Hash] options
    #   - :max_depth [Integer] maximum depth (default: from configuration)
    #   - :include_nullify [Boolean] include nullify associations (default: from configuration)
    #   - :include_restrict [Boolean] include restrict associations (default: from configuration)
    # @return [Hash] hash of model names to record counts
    def calculate(record, options = {})
      tree_builder = DependencyTree.new(@configuration)
      tree = tree_builder.build(record.class, options)

      impact = Hash.new(0)
      # Start with root node's children
      tree.children.each do |child|
        calculate_node_impact(child, record, impact)
      end
      impact
    end

    # Perform a dry run to see what would be deleted
    #
    # @param record [ActiveRecord::Base] record to analyze
    # @param options [Hash] options (same as #calculate)
    # @return [Hash] detailed impact information with counts and sample IDs
    def dry_run(record, options = {})
      tree_builder = DependencyTree.new(@configuration)
      tree = tree_builder.build(record.class, options)

      impact = {}
      # Start with root node's children
      tree.children.each do |child|
        calculate_detailed_impact(child, record, impact)
      end
      impact
    end

    private

    def calculate_node_impact(node, record, impact)
      # Get associated records
      associated_records = get_associated_records(record, node.association_name)
      return if associated_records.nil?
      return if associated_records.respond_to?(:empty?) && associated_records.empty?

      # Count records based on dependent type
      count = count_records(associated_records, node.dependent_type)
      impact[node.model_name] += count if count.positive?

      # Recursively calculate impact for children
      return unless %i[destroy destroy_async].include?(node.dependent_type)

      Array(associated_records).each do |assoc_record|
        node.children.each do |child|
          calculate_node_impact(child, assoc_record, impact)
        end
      end
    end

    def calculate_detailed_impact(node, record, impact)
      # Get associated records
      associated_records = get_associated_records(record, node.association_name)
      return if associated_records.nil?
      return if associated_records.respond_to?(:empty?) && associated_records.empty?

      # Store detailed information
      records_array = Array(associated_records)
      count = count_records(associated_records, node.dependent_type)

      if count.positive?
        impact[node.model_name] ||= {
          count: 0,
          dependent_type: node.dependent_type,
          sample_ids: []
        }
        impact[node.model_name][:count] += count
        impact[node.model_name][:sample_ids] += records_array.map(&:id)
        impact[node.model_name][:sample_ids].uniq!
        impact[node.model_name][:sample_ids] = impact[node.model_name][:sample_ids].first(5)
      end

      # Recursively calculate impact for children
      return unless %i[destroy destroy_async].include?(node.dependent_type)

      records_array.each do |assoc_record|
        node.children.each do |child|
          calculate_detailed_impact(child, assoc_record, impact)
        end
      end
    end

    def get_associated_records(record, association_name)
      return nil unless record.respond_to?(association_name)

      begin
        record.public_send(association_name)
      rescue ActiveRecord::RecordNotFound, NoMethodError
        nil
      end
    end

    def count_records(records, dependent_type)
      case dependent_type
      when :destroy, :delete_all, :destroy_async
        if records.respond_to?(:count)
          records.count
        else
          records.nil? ? 0 : 1
        end
      when :nullify
        # Nullify doesn't delete records, just sets foreign key to null
        0
      when :restrict_with_exception, :restrict_with_error
        # Restrict prevents deletion if records exist
        0
      else
        0
      end
    end
  end
end
