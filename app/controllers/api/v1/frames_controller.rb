# frozen_string_literal: true

module Api
  module V1
    class FramesController < ApplicationController
      def show
        frame = Frame.find(params[:id])
        metrics = FrameMetricsQuery.new(frame).call

        render json: metrics, status: :ok
      end

      def create
        result = FrameCreator.new(frame_params, circles_params).call

        if result.success?
          render json: FrameSerializer.new(result.frame).as_json,
                 status: :created
        else
          render json: { errors: result.errors },
                 status: :unprocessable_entity
        end
      end

      def destroy
        frame = Frame.find(params[:id])

        if frame.circles.any?
          render json: {
            error: 'Cannot delete frame with associated circles'
          }, status: :unprocessable_entity
        else
          frame.destroy!
          head :no_content
        end
      end

      private

      def frame_params
        params.expect(frame: %i[center_x center_y width height])
      end

      def circles_params
        return [] if params[:circles].blank?

        params[:circles].map do |circle_param|
          circle_param.permit(:center_x, :center_y, :diameter).to_h
        end
      end
    end
  end
end
