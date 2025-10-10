# frozen_string_literal: true

class CircleSerializer
  def initialize(circle)
    @circle = circle
  end

  def as_json
    {
      id: @circle.id,
      frame_id: @circle.frame_id,
      center_x: @circle.center_x.to_f,
      center_y: @circle.center_y.to_f,
      diameter: @circle.diameter.to_f,
      radius: @circle.radius.to_f,
      created_at: @circle.created_at,
      updated_at: @circle.updated_at
    }
  end
end
