# frozen_string_literal: true

class CirclesWithinRadiusQuery
  def initialize(center_x:, center_y:, radius:, frame_id: nil)
    @center_x = BigDecimal(center_x.to_s)
    @center_y = BigDecimal(center_y.to_s)
    @radius = BigDecimal(radius.to_s)
    @frame_id = frame_id
  end

  def call
    scope = base_scope
    scope = scope.where(frame_id: @frame_id) if @frame_id.present?

    scope = SpatialCalculator.bounding_box_filter(scope, @center_x, @center_y, @radius)

    scope.select do |circle|
      SpatialCalculator.circle_within_radius?(
        circle,
        @center_x,
        @center_y,
        @radius
      )
    end
  end

  private

  def base_scope
    Circle.includes(:frame)
  end
end
