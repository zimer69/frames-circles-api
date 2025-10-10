# frozen_string_literal: true

FactoryBot.define do
  factory :frame do
    center_x { 500.0 }
    center_y { 500.0 }
    width { 200.0 }
    height { 200.0 }

    trait :large do
      width { 500.0 }
      height { 500.0 }
    end

    trait :small do
      width { 50.0 }
      height { 50.0 }
    end

    trait :with_circles do
      transient do
        circles_count { 3 }
      end

      after(:create) do |frame, evaluator|
        create_list(:circle, evaluator.circles_count, frame: frame)
      end
    end
  end
end
