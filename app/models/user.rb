class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :recoverable, :rememberable,
         :confirmable, :jwt_authenticatable, :validatable,
         jwt_revocation_strategy: Devise::JWT::RevocationStrategies::Null

  enum :role, [:buyer, :admin]
  validates :first_name, :last_name, :email, presence: true
end
