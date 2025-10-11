# frozen_string_literal: true

class Circle < ApplicationRecord
  belongs_to :frame

  validates :center_x, :center_y, :diameter, presence: true, numericality: true
  validates :diameter, numericality: { greater_than: 0 }
  validate :must_be_completely_inside_frame
  validate :cannot_touch_other_circles_in_frame

  def radius
    @radius ||= diameter / 2.0
  end

  def clear_radius_cache
    @radius = nil
  end

  def distance_to(other_circle)
    dx = center_x - other_circle.center_x
    dy = center_y - other_circle.center_y
    Math.sqrt((dx * dx) + (dy * dy))
  end

  def touches_or_overlaps?(other_circle)
    return false if other_circle.id == id

    distance = distance_to(other_circle)
    sum_of_radii = radius + other_circle.radius

    distance <= sum_of_radii
  end

  private

  def must_be_completely_inside_frame
    return if frame.blank?
    return if center_x.nil? || center_y.nil? || diameter.nil?

    return if frame.contains_circle_completely?(self)

    errors.add(:base, 'Circle must be completely inside frame boundaries')
  end

  def cannot_touch_other_circles_in_frame
    return unless frame

    frame.circles.where.not(id: id).find_each do |other_circle|
      if touches_or_overlaps?(other_circle)
        errors.add(:base, 'Circle touches or overlaps with another circle in frame')
        break
      end
    end
  end
end
