# frozen_string_literal: true

class Api::V1::CirclesController < ApplicationController
  def index
    validate_query_params!

    circles = CirclesWithinRadiusQuery.new(
      center_x: params[:center_x],
      center_y: params[:center_y],
      radius: params[:radius],
      frame_id: params[:frame_id]
    ).call

    render json: circles.map { |c| CircleSerializer.new(c).as_json },
           status: :ok
  end

  def update
    circle = Circle.find(params[:id])

    if params[:circle]&.key?(:diameter)
      warning_message = '⚠️ Diameter cannot be updated and will be ignored.'
      params[:circle].delete(:diameter)
    end

    if circle.update(circle_params)
      response = CircleSerializer.new(circle).as_json
      response[:warning] = warning_message if warning_message
      render json: response, status: :ok
    else
      render json: { errors: circle.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    circle = Circle.find(params[:id])
    circle.destroy!

    head :no_content
  end

  private

  def circle_params
    params.expect(circle: %i[center_x center_y])
  end

  def validate_query_params!
    required = %i[center_x center_y radius]
    missing = required.select { |param| params[param].blank? }

    return unless missing.any?

    render json: {
      error: "Missing required parameters: #{missing.join(', ')}"
    }, status: :bad_request
  end
end
