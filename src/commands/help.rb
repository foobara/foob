module Foobara
  module CommandConnectors
    class Foob < ShCliConnector
      module Commands
        class Help < ShCliConnector::Commands::Help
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
            SUPPORTED_ACTIONS
          end

          def print_usage_for_argument
            case argument
            when "generate"
              output.puts "Usage: #{program_name} generate GENERATOR_KEY [GENERATOR_OPTIONS]"
            when "version", "console"
              output.puts "Usage: #{program_name} #{argument}"
            else
              super
            end
          end

          def print_available_commands
          end
        end
      end
    end
  end
end
