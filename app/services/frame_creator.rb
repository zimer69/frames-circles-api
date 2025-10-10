# frozen_string_literal: true

class FrameCreator
  def initialize(frame_params, circles_params = [])
    @frame_params = frame_params
    @circles_params = circles_params
  end

  def call
    result = Result.new

    ActiveRecord::Base.transaction do
      frame = Frame.new(@frame_params)

      unless frame.valid?
        result.errors = frame.errors.full_messages
        raise ActiveRecord::Rollback
      end

      frame.save!

      @circles_params.each do |circle_params|
        circle = frame.circles.build(circle_params)

        unless circle.valid?
          result.errors = circle.errors.full_messages
          raise ActiveRecord::Rollback
        end

        circle.save!
      end

      result.success = true
      result.frame = frame
    end

    result
  end

  class Result
    attr_accessor :success, :frame, :errors

    def initialize
      @success = false
      @frame = nil
      @errors = []
    end

    def success?
      @success
    end
  end
end
