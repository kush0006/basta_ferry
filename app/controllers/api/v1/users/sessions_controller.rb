module Api
  module V1
    class Users::SessionsController < Devise::SessionsController

      def create
        user = User.find_by(email: sign_in_params[:email])

        if user.nil? || !user.valid_password?(sign_in_params[:password])
          return render_unauthorized('Invalid email or password.')
        end

        unless user.confirmed?
          return render_unauthorized('You need to confirm your email address before continuing.')
        end

        access_token = generate_access_token(user)
        refresh_token = generate_refresh_token(user)

        render json: {
          message: 'Logged in successfully.',
          user: UserSerializer.new(user),
          access_token: access_token,
          refresh_token: refresh_token
        }, status: :ok
      end

      def destroy
        if current_user_from_token
          render json: { message: 'Logged out successfully.' }, status: :ok
        else
          render_unauthorized('Logout failed.')
        end
      end

      private

      def sign_in_params
        params.require(:user).permit(:email, :password)
      end

      def render_unauthorized(message)
        render json: { message: message }, status: :unauthorized
      end

      def generate_access_token(user)
        JWT.encode(
          { sub: user.id, exp: 1.hour.from_now.to_i, type: 'access' },
          Rails.application.credentials.devise[:jwt_secret_key],
          'HS256'
        )
      end

      def generate_refresh_token(user)
        JWT.encode(
          { sub: user.id, exp: 30.days.from_now.to_i, type: 'refresh' },
          Rails.application.credentials.devise[:jwt_secret_key],
          'HS256'
        )
      end

      def current_user_from_token
        token = request.headers['Authorization']&.split(' ')&.last
        return nil unless token

        payload = JWT.decode(
          token,
          Rails.application.credentials.devise[:jwt_secret_key],
          true,
          algorithm: 'HS256'
        ).first

        User.find_by(id: payload['sub'])
      rescue JWT::DecodeError, ActiveRecord::RecordNotFound
        nil
      end
    end
  end
end
