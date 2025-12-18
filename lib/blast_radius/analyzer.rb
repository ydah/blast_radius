# frozen_string_literal: true

module BlastRadius
  class Analyzer
    # Analyze model associations and extract those with dependent options
    #
    # @param model_class [Class] ActiveRecord model class
    # @return [Array<Hash>] array of association information
    #   - :name [Symbol] association name
    #   - :type [Symbol] :has_many, :has_one, :belongs_to
    #   - :dependent [Symbol] :destroy, :delete_all, etc.
    #   - :class_name [String] associated model name
    #   - :through [Symbol, nil] through association name if applicable
    def analyze(model_class)
      return [] unless valid_model?(model_class)

      associations = []

      model_class.reflect_on_all_associations.each do |reflection|
        next unless has_dependent_option?(reflection)

        associations << build_association_info(reflection)
      end

      associations
    end

    # Get all models in Rails application
    # @return [Array<Class>] array of ActiveRecord model classes
    def all_models
      if defined?(Rails)
        Rails.application.eager_load!
        ApplicationRecord.descendants
      else
        []
      end
    end

    private

    def valid_model?(model_class)
      model_class.is_a?(Class) && model_class < ActiveRecord::Base
    end

    def has_dependent_option?(reflection)
      reflection.options[:dependent].present?
    end

    def build_association_info(reflection)
      {
        name: reflection.name,
        type: reflection.macro,
        dependent: reflection.options[:dependent],
        class_name: reflection.class_name,
        through: reflection.options[:through],
        polymorphic: reflection.options[:polymorphic] || false
      }
    end
  end
end
