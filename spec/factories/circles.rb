# frozen_string_literal: true

FactoryBot.define do
  factory :circle do
    association :frame
    center_x { frame.center_x }
    center_y { frame.center_y }
    diameter { 20.0 }

    trait :small do
      diameter { 10.0 }
    end

    trait :large do
      diameter { 50.0 }
    end
  end
end
