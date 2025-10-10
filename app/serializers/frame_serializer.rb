# frozen_string_literal: true

class FrameSerializer
  def initialize(frame)
    @frame = frame
  end

  def as_json
    {
      id: @frame.id,
      center_x: @frame.center_x.to_f,
      center_y: @frame.center_y.to_f,
      width: @frame.width.to_f,
      height: @frame.height.to_f,
      circles_count: @frame.circles.count,
      created_at: @frame.created_at,
      updated_at: @frame.updated_at
    }
  end
end
