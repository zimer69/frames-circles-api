# frozen_string_literal: true

class Frame < ApplicationRecord
  has_many :circles, dependent: :restrict_with_error

  validates :center_x, :center_y, :width, :height, presence: true, numericality: true
  validates :width, :height, numericality: { greater_than: 0 }
  validate :cannot_overlap_with_existing_frames, on: :create

  def left_boundary
    @left_boundary ||= center_x - (width / 2)
  end

  def right_boundary
    @right_boundary ||= center_x + (width / 2)
  end

  def top_boundary
    @top_boundary ||= center_y + (height / 2)
  end

  def bottom_boundary
    @bottom_boundary ||= center_y - (height / 2)
  end

  def clear_boundary_cache
    @left_boundary = @right_boundary = @top_boundary = @bottom_boundary = nil
  end

  def overlaps_with?(other_frame)
    return false if other_frame.id == id

    horizontal_overlap = left_boundary <= other_frame.right_boundary &&
                         right_boundary >= other_frame.left_boundary

    vertical_overlap = bottom_boundary <= other_frame.top_boundary &&
                       top_boundary >= other_frame.bottom_boundary

    horizontal_overlap && vertical_overlap
  end

  def contains_circle_completely?(circle)
    radius = circle.radius

    (circle.center_x - radius) >= left_boundary &&
      (circle.center_x + radius) <= right_boundary &&
      (circle.center_y - radius) >= bottom_boundary &&
      (circle.center_y + radius) <= top_boundary
  end

  private

  def cannot_overlap_with_existing_frames
    return if [center_x, center_y, width, height].any?(&:nil?)

    Frame.where.not(id: id).find_each do |other_frame|
      if overlaps_with?(other_frame)
        errors.add(:base, 'Frame overlaps or touches existing frame')
        break
      end
    end
  end
end
