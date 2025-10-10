# frozen_string_literal: true

module Api
  module V1
    class CirclesController < ApplicationController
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

        if circle.update(circle_params)
          render json: CircleSerializer.new(circle).as_json,
                 status: :ok
        else
          render json: { errors: circle.errors.full_messages },
                 status: :unprocessable_entity
        end
      end

      def destroy
        circle = Circle.find(params[:id])
        circle.destroy!

        head :no_content
      end

      private

      def circle_params
        params.expect(circle: %i[center_x center_y diameter])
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
  end
end
