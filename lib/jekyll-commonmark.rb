# frozen_string_literal: true

module Jekyll
  module Converters
    class Markdown
      class CommonMark
        def initialize(config)
          Jekyll::External.require_with_graceful_fail "commonmarker"
          @commonmark_opts = setup_options(config)
        end

        def convert(content)
          kwargs = { :options => @commonmark_opts[:options] }
          kwargs[:plugins] = @commonmark_opts[:plugins] if @commonmark_opts.key?(:plugins)
          Commonmarker.to_html(content, **kwargs)
        rescue ArgumentError, TypeError, NoMethodError => e
          Jekyll.logger.error "CommonMark:", "Failed to convert markdown: #{e.message}"
          Jekyll.logger.error "CommonMark:", "Check your 'commonmark' configuration in _config.yml"
          raise e
        end

        private

        def setup_options(config)
          cm_config = config["commonmark"]
          return { :options => {} } unless cm_config.is_a?(Hash)

          result = { :options => symbolize_keys_recursive(cm_config["options"] || {}) }
          if cm_config.key?("plugins")
            result[:plugins] =
              symbolize_keys_recursive(cm_config["plugins"])
          end

          validate_options(result[:options])
          result
        rescue NoMethodError
          { :options => {} }
        end

        def validate_options(options)
          return unless options.is_a?(Hash)

          valid_sections = Commonmarker::Config::OPTIONS
          options.each do |section, section_opts|
            unless valid_sections.key?(section)
              Jekyll.logger.warn "CommonMark:", "'#{section}' is not a valid option section"
              Jekyll.logger.info "Valid sections:", valid_sections.keys.join(", ")
              next
            end

            next unless section_opts.is_a?(Hash)

            valid_keys = valid_sections[section]
            section_opts.each_key do |key|
              unless valid_keys.key?(key)
                Jekyll.logger.warn "CommonMark:", "'#{key}' is not a valid option for '#{section}'"
                Jekyll.logger.info "Valid #{section} options:", valid_keys.keys.join(", ")
              end
            end
          end
        end

        def symbolize_keys_recursive(obj)
          case obj
          when Hash
            obj.each_with_object({}) do |(key, value), result|
              result[key.to_sym] = symbolize_keys_recursive(value)
            end
          else
            obj
          end
        end
      end
    end
  end
end
