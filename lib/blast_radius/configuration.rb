# frozen_string_literal: true

module BlastRadius
  class Configuration
    attr_accessor :max_depth,
                  :default_format,
                  :include_nullify,
                  :include_restrict,
                  :exclude_models,
                  :enable_web_ui,
                  :colorize,
                  :colors

    def initialize
      @max_depth = 10
      @default_format = :text
      @include_nullify = false
      @include_restrict = false
      @exclude_models = [/^HABTM_/, /^ActiveStorage::/]
      @enable_web_ui = false
      @colorize = true
      @colors = {
        destroy: :red,
        delete_all: :yellow,
        destroy_async: :magenta,
        nullify: :blue,
        restrict: :gray
      }
    end
  end
end
