# Be sure to restart your server when you modify this file.

# Configure parameters to be filtered from the log file. Use this to limit dissemination of
# temporary values for wrap_parameters.
ActiveSupport.on_load(:action_controller) do
  wrap_parameters format: [:json] if respond_to?(:wrap_parameters)
end

# To enable root element in JSON by default.
# ActiveSupport.on_load(:active_record) do
#  self.include_root_in_json = true
# end
