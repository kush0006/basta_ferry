class UserSerializer < ActiveModel::Serializer
  attributes :id, :email, :first_name, :last_name, :phone, :role, :confirmed_at, :created_at, :updated_at
end
