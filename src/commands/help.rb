module Foobara
  module CommandConnectors
    class Foob < ShCliConnector
      module Commands
        class Help < ShCliConnector::Commands::Help
          BASIC_GLOBAL_OPTIONS = /--(help|verbose|version)\b/

          def command_class
            return @command_class if defined?(@command_class)

            @command_class = if argument
                               generate_command_class = command_connector.generator_key_to_command_class(argument)

                               if generate_command_class
                                 # Using send hack here to transform the class without having to register it
                                 command_connector.send(:transform_command_class, generate_command_class)
                               else
                                 super
                               end
                             end
          end

          def known_actions
            [*super, "generate", "version", "console"]
          end

          def print_global_options
            if request.globalish_options[:verbose]
              super
            else
              output.puts
              output.puts "Global Options:"
              output.puts
              output.puts request.globalish_parser.parser.summarize.grep(BASIC_GLOBAL_OPTIONS)
            end
          end
        end
      end
    end
  end
end
