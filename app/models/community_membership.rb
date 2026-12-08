class CommunityMembership < ApplicationRecord
  belongs_to :user
  belongs_to :community
  belongs_to :role
  
end
