module Api
  module V1
    module Users
      class PasswordsController < Devise::PasswordsController
        respond_to :json

        def create
          self.resource = resource_class.send_reset_password_instructions(resource_params)
          if successfully_sent?(resource)
            render json: { message: 'Reset password instructions sent successfully.' }, status: :ok
          else
            render json: { message: resource.errors.full_messages.compact * ' and ' }, status: :unprocessable_entity
          end
        end

        def update
          self.resource = resource_class.reset_password_by_token(resource_params)
          if resource.errors.empty?
            render json: { message: 'Password has been reset successfully.' }, status: :ok
          else
            render json: { message: resource.errors.full_messages.compact * ' and ' }, status: :unprocessable_entity
          end
        end
      end
    end
  end
end