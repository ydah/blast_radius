# frozen_string_literal: true

require 'rails/railtie'

module BlastRadius
  class Railtie < Rails::Railtie
    railtie_name :blast_radius

    rake_tasks do
      load 'tasks/blast_radius.rake'
    end

    # Add ActiveRecord extensions
    initializer 'blast_radius.active_record' do
      ActiveSupport.on_load(:active_record) do
        extend BlastRadius::ActiveRecordExtension::ClassMethods
        include BlastRadius::ActiveRecordExtension::InstanceMethods
      end
    end
  end
end
