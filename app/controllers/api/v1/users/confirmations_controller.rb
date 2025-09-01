module Api
  module V1
    module Users
      class ConfirmationsController < Devise::ConfirmationsController
        respond_to :json

        def show
          self.resource = resource_class.confirm_by_token(params[:confirmation_token])

          if resource.errors.empty?
            sign_in(resource)
            token = Warden::JWTAuth::UserEncoder.new.call(resource, :api_v1_user, nil).first
            UserMailer.welcome(resource).deliver_later
            render json: { message: 'Your email address has been successfully confirmed.', user: UserSerializer.new(resource), access_token: token }, status: :ok
          else
            render json: { message: 'Confirmation failed', errors: resource.errors.full_messages.compact * ' and ' }, status: :unprocessable_entity
          end
        end
      end
    end
  end
end
