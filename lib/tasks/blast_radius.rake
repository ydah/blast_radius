# frozen_string_literal: true

namespace :blast_radius do
  desc 'Visualize dependency tree for all models or a specific model'
  task :visualize, %i[model_name format] => :environment do |_t, args|
    require 'blast_radius'

    format = (args[:format] || ENV['FORMAT'] || 'text').to_sym

    if args[:model_name]
      # Visualize specific model
      begin
        model_class = args[:model_name].constantize
        output = model_class.blast_radius(format: format)
        puts output
      rescue NameError
        puts "Error: Model '#{args[:model_name]}' not found"
        exit 1
      end
    else
      # Visualize all models
      analyzer = BlastRadius::Analyzer.new
      models = analyzer.all_models

      puts "Found #{models.size} models:"
      puts

      models.each do |model|
        puts "=== #{model.name} ==="
        output = model.blast_radius(format: format)
        puts output
        puts
      end
    end
  end

  desc 'Calculate the impact of deleting a specific record'
  task :impact, %i[model_name record_id] => :environment do |_t, args|
    require 'blast_radius'

    unless args[:model_name] && args[:record_id]
      puts 'Usage: rake blast_radius:impact[ModelName,record_id]'
      exit 1
    end

    begin
      model_class = args[:model_name].constantize
      record = model_class.find(args[:record_id])

      calculator = BlastRadius::ImpactCalculator.new
      impact = calculator.dry_run(record)

      puts "Impact of deleting #{model_class.name}##{record.id}:"
      puts

      if impact.empty?
        puts 'No dependent records would be affected.'
      else
        total_count = impact.values.sum { |v| v[:count] }
        puts "Total records affected: #{total_count}"
        puts

        impact.each do |model_name, info|
          puts "#{model_name}:"
          puts "  Count: #{info[:count]}"
          puts "  Dependent type: #{info[:dependent_type]}"
          puts "  Sample IDs: #{info[:sample_ids].join(', ')}"
          puts
        end
      end
    rescue NameError
      puts "Error: Model '#{args[:model_name]}' not found"
      exit 1
    rescue ActiveRecord::RecordNotFound
      puts "Error: #{args[:model_name]}##{args[:record_id]} not found"
      exit 1
    end
  end

  desc 'Generate HTML visualization and save to file'
  task :html, %i[model_name output_file] => :environment do |_t, args|
    require 'blast_radius'

    unless args[:model_name]
      puts 'Usage: rake blast_radius:html[ModelName,output_file]'
      exit 1
    end

    output_file = args[:output_file] || 'blast_radius.html'

    begin
      model_class = args[:model_name].constantize
      html = model_class.blast_radius(format: :html)

      File.write(output_file, html)
      puts "HTML visualization saved to: #{output_file}"
    rescue NameError
      puts "Error: Model '#{args[:model_name]}' not found"
      exit 1
    end
  end
end
