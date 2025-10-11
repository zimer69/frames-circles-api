# frozen_string_literal: true

class FrameMetricsQuery
  def initialize(frame)
    @frame = frame
  end

  def call
    circles = @frame.circles.to_a

    {
      center_x: @frame.center_x.to_f,
      center_y: @frame.center_y.to_f,
      width: @frame.width.to_f,
      height: @frame.height.to_f,
      total_circles: circles.size,
      highest_circle: find_highest_circle(circles),
      lowest_circle: find_lowest_circle(circles),
      leftmost_circle: find_leftmost_circle(circles),
      rightmost_circle: find_rightmost_circle(circles)
    }
  end

  private

  def find_highest_circle(circles)
    return nil if circles.empty?

    circle = circles.max_by(&:center_y)
    circle_position(circle)
  end

  def find_lowest_circle(circles)
    return nil if circles.empty?

    circle = circles.min_by(&:center_y)
    circle_position(circle)
  end

  def find_leftmost_circle(circles)
    return nil if circles.empty?

    circle = circles.min_by(&:center_x)
    circle_position(circle)
  end

  def find_rightmost_circle(circles)
    return nil if circles.empty?

    circle = circles.max_by(&:center_x)
    circle_position(circle)
  end

  def circle_position(circle)
    return nil unless circle

    { x: circle.center_x.to_f, y: circle.center_y.to_f }
  end
end
