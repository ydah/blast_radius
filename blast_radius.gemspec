# frozen_string_literal: true

require_relative 'lib/blast_radius/version'

Gem::Specification.new do |spec|
  spec.name = 'blast_radius'
  spec.version = BlastRadius::VERSION
  spec.authors = ['Yudai Takada']
  spec.email = ['t.yudai92@gmail.com']

  spec.summary = 'Visualize the cascade deletion impact in Rails applications'
  spec.description = 'A gem to visualize which records will be deleted due to dependent: :destroy and similar options in ActiveRecord associations'
  spec.homepage = 'https://github.com/ydah/blast_radius'
  spec.license = 'MIT'
  spec.required_ruby_version = '>= 3.0.0'

  spec.metadata['homepage_uri'] = spec.homepage
  spec.metadata['source_code_uri'] = spec.homepage
  spec.metadata['changelog_uri'] = "#{spec.homepage}/blob/main/CHANGELOG.md"

  spec.files = Dir.glob('{lib,app,config}/**/*') + ['README.md', 'LICENSE.txt', 'CHANGELOG.md']
  spec.bindir = 'exe'
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ['lib']

  spec.add_dependency 'activerecord', '>= 6.1'
  spec.add_dependency 'activesupport', '>= 6.1'
  spec.add_development_dependency 'rails', '>= 6.1'
  spec.add_development_dependency 'rspec', '~> 3.0'
  spec.add_development_dependency 'rubocop', '~> 1.0'
  spec.add_development_dependency 'rubocop-rspec', '~> 2.0'
  spec.add_development_dependency 'sqlite3', '~> 2.10'
end
