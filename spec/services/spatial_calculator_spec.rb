# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SpatialCalculator do
  describe '.distance_between_points' do
    it 'calculates distance correctly' do
      distance = described_class.distance_between_points(0, 0, 3, 4)
      expect(distance).to eq(5.0)
    end

    it 'handles negative coordinates' do
      distance = described_class.distance_between_points(-3, -4, 0, 0)
      expect(distance).to eq(5.0)
    end

    it 'handles same point' do
      distance = described_class.distance_between_points(5, 5, 5, 5)
      expect(distance).to eq(0.0)
    end
  end

  describe '.circle_within_radius?' do
    let(:frame) { create(:frame, center_x: 100, center_y: 100, width: 200, height: 200) }
    let(:circle) { create(:circle, frame: frame, center_x: 110, center_y: 110, diameter: 20) }

    context 'when circle is completely within radius' do
      it 'returns true' do
        result = described_class.circle_within_radius?(circle, 100, 100, 50)
        expect(result).to be true
      end
    end

    context 'when circle extends beyond radius' do
      it 'returns false' do
        result = described_class.circle_within_radius?(circle, 100, 100, 15)
        expect(result).to be false
      end
    end

    context 'when circle is exactly at radius edge' do
      it 'returns true' do
        result = described_class.circle_within_radius?(circle, 100, 100, 24.142135623730951)
        expect(result).to be true
      end
    end
  end

  describe '.bounding_box_filter' do
    let(:frame) { create(:frame, center_x: 100, center_y: 100, width: 400, height: 400) }
    let!(:circle_inside) { create(:circle, frame: frame, center_x: 110, center_y: 110, diameter: 10) }
    let!(:circle_outside) { create(:circle, frame: frame, center_x: 200, center_y: 200, diameter: 10) }

    it 'filters circles within bounding box' do
      result = described_class.bounding_box_filter(Circle.all, 100, 100, 50)
      expect(result).to include(circle_inside)
      expect(result).not_to include(circle_outside)
    end
  end
end
