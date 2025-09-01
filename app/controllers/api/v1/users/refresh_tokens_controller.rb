class Api::V1::Users::RefreshTokensController < ApplicationController

  def create
    refresh_token = params[:refresh_token]
    begin
      decoded = JWT.decode(refresh_token, Rails.application.credentials.devise[:jwt_secret_key], true, algorithm: 'HS256' ).first

      return render json: { message: 'Invalid token type' }, status: :unauthorized unless decoded['type'] == 'refresh'
      user = User.find(decoded['sub'])
      access_token, _ = Warden::JWTAuth::UserEncoder.new.call(user, :user, nil)
      render json: { access_token: access_token, user: UserSerializer.new(user)}, status: :ok
    rescue JWT::ExpiredSignature
      render json: { message: 'Refresh token expired' }, status: :unauthorized
    rescue => e
      render json: { message: 'Invalid refresh token' }, status: :unauthorized
    end
  end
end
