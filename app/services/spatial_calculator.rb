# frozen_string_literal: true

class SpatialCalculator
  def self.distance_between_points(x1, y1, x2, y2)
    dx = x2 - x1
    dy = y2 - y1
    Math.sqrt((dx * dx) + (dy * dy))
  end

  def self.circle_within_radius?(circle, center_x, center_y, search_radius)
    distance_to_center = distance_between_points(
      circle.center_x,
      circle.center_y,
      center_x,
      center_y
    )

    distance_to_center + circle.radius <= search_radius
  end

  def self.bounding_box_filter(circles_scope, center_x, center_y, radius)
    circles_scope.where(
      'center_x BETWEEN ? AND ?',
      center_x - radius,
      center_x + radius
    ).where(
      'center_y BETWEEN ? AND ?',
      center_y - radius,
      center_y + radius
    )
  end
end
