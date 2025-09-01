module Api
  module V1
    class Users::RegistrationsController < Devise::RegistrationsController
      skip_before_action :authenticate_user!, only: [:create]
      respond_to :json

      def create
        build_resource(sign_up_params)
        resource.save
        if resource.persisted?
          render json: { message: 'Signed up successfully.'}, status: :ok
        else
          render json: { message: 'Signup failed.', errors: resource.errors.full_messages.compact * ' and ' }, status: :unprocessable_entity
        end
      end

      private

      def sign_up_params
        params.require(:user).permit(:first_name, :last_name, :email, :password, :password_confirmation, :role, :phone)
      end
    end
  end
end
