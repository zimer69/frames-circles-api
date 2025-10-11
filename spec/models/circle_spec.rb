# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Circle, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:frame) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:center_x) }
    it { is_expected.to validate_presence_of(:center_y) }
    it { is_expected.to validate_presence_of(:diameter) }
    it { is_expected.to validate_numericality_of(:diameter).is_greater_than(0) }

    it 'is invalid when numeric fields contain non-numeric values' do
      circle = build(:circle, center_x: 'abc', center_y: 'xyz', diameter: 'test')
      expect(circle).not_to be_valid
      expect(circle.errors[:center_x]).to include('is not a number')
      expect(circle.errors[:diameter]).to include('is not a number')
    end
  end

  describe '#radius' do
    it 'calculates radius correctly' do
      circle = build(:circle, diameter: 20)
      expect(circle.radius).to eq(10.0)
    end
  end

  describe '#clear_radius_cache' do
    let(:circle) { build(:circle, diameter: 20) }

    it 'clears memoized radius' do
      circle.radius
      circle.clear_radius_cache

      expect(circle.instance_variable_get(:@radius)).to be_nil
    end
  end

  describe '#distance_to' do
    let(:circle1) { build(:circle, center_x: 0, center_y: 0) }
    let(:circle2) { build(:circle, center_x: 3, center_y: 4) }

    it 'calculates Euclidean distance' do
      expect(circle1.distance_to(circle2)).to eq(5.0)
    end
  end

  describe '#touches_or_overlaps?' do
    let(:frame) { create(:frame, center_x: 100, center_y: 100, width: 200, height: 200) }
    let(:circle1) { create(:circle, frame: frame, center_x: 80, center_y: 80, diameter: 20) }

    context 'when circles overlap' do
      let(:circle2) { build(:circle, frame: frame, center_x: 85, center_y: 85, diameter: 20) }

      it 'returns true' do
        expect(circle1.touches_or_overlaps?(circle2)).to be true
      end
    end

    context 'when circles touch exactly' do
      let(:circle2) { build(:circle, frame: frame, center_x: 100, center_y: 80, diameter: 20) }

      it 'returns true' do
        expect(circle1.touches_or_overlaps?(circle2)).to be true
      end
    end

    context 'when circles are separate' do
      let(:circle2) { build(:circle, frame: frame, center_x: 120, center_y: 120, diameter: 20) }

      it 'returns false' do
        expect(circle1.touches_or_overlaps?(circle2)).to be false
      end
    end
  end

  describe 'containment validation' do
    let(:frame) { create(:frame, center_x: 100, center_y: 100, width: 100, height: 100) }

    it 'prevents circle from extending outside frame' do
      circle = build(:circle, frame: frame, center_x: 145, center_y: 100, diameter: 20)

      expect(circle).not_to be_valid
      expect(circle.errors[:base]).to include('Circle must be completely inside frame boundaries')
    end

    it 'allows circle completely inside frame' do
      circle = build(:circle, frame: frame, center_x: 100, center_y: 100, diameter: 20)

      expect(circle).to be_valid
    end
  end

  describe 'collision validation' do
    let(:frame) { create(:frame, center_x: 100, center_y: 100, width: 200, height: 200) }
    let!(:existing_circle) { create(:circle, frame: frame, center_x: 80, center_y: 80, diameter: 20) }

    it 'prevents circles from touching' do
      touching_circle = build(:circle, frame: frame, center_x: 100, center_y: 80, diameter: 20)

      expect(touching_circle).not_to be_valid
      expect(touching_circle.errors[:base]).to include('Circle touches or overlaps with another circle in frame')
    end

    it 'allows non-touching circles' do
      separate_circle = build(:circle, frame: frame, center_x: 120, center_y: 120, diameter: 20)

      expect(separate_circle).to be_valid
    end
  end
end
