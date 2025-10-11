# frozen_string_literal: true

class Api::V1::FrameCirclesController < ApplicationController
  def create
    frame = Frame.find(params[:frame_id])
    circle = frame.circles.build(circle_params)

    if circle.save
      render json: CircleSerializer.new(circle).as_json,
             status: :created
    else
      render json: { errors: circle.errors.full_messages },
             status: :unprocessable_entity
    end
  end

  private

  def circle_params
    params.expect(circle: %i[center_x center_y diameter])
  end
end
