class ApplicationController < ActionController::API
  before_action :authenticate_user!

  private

  def authenticate_user!
    unless current_user
      render json: { message: 'Unauthorized' }, status: :unauthorized
    end
  end

  def current_user
    return @current_user if defined?(@current_user)

    token = request.headers['Authorization']&.split(' ')&.last
    return nil unless token

    begin
      payload = JWT.decode(
        token,
        Rails.application.credentials.devise[:jwt_secret_key],
        true,
        algorithm: 'HS256'
      ).first

      @current_user = User.find_by(id: payload['sub'])
    rescue JWT::ExpiredSignature
      render json: { message: 'Token has expired' }, status: :unauthorized and return nil
    rescue JWT::DecodeError
      render json: { message: 'Invalid token' }, status: :unauthorized and return nil
    end

    @current_user
  end
end
