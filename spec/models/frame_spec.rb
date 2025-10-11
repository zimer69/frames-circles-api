# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Frame, type: :model do
  describe 'associations' do
    it { is_expected.to have_many(:circles).dependent(:restrict_with_error) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:center_x) }
    it { is_expected.to validate_presence_of(:center_y) }
    it { is_expected.to validate_presence_of(:width) }
    it { is_expected.to validate_presence_of(:height) }
    it { is_expected.to validate_numericality_of(:width).is_greater_than(0) }
    it { is_expected.to validate_numericality_of(:height).is_greater_than(0) }

    it 'is invalid when numeric fields contain non-numeric values' do
      frame = build(:frame, center_x: 'casa', center_y: '6000', width: 'abc', height: '3000.0')
      expect(frame).not_to be_valid
      expect(frame.errors[:center_x]).to include('is not a number')
      expect(frame.errors[:width]).to include('is not a number')
    end
  end

  describe 'boundary calculations' do
    let(:frame) { create(:frame, center_x: 100, center_y: 100, width: 100, height: 100) }

    it 'calculates left boundary' do
      expect(frame.left_boundary).to eq(50)
    end

    it 'calculates right boundary' do
      expect(frame.right_boundary).to eq(150)
    end

    it 'calculates top boundary' do
      expect(frame.top_boundary).to eq(150)
    end

    it 'calculates bottom boundary' do
      expect(frame.bottom_boundary).to eq(50)
    end
  end

  describe '#clear_boundary_cache' do
    let(:frame) { create(:frame, center_x: 100, center_y: 100, width: 100, height: 100) }

    it 'clears memoized boundaries' do
      frame.left_boundary
      frame.right_boundary
      frame.top_boundary
      frame.bottom_boundary

      frame.clear_boundary_cache

      expect(frame.instance_variable_get(:@left_boundary)).to be_nil
      expect(frame.instance_variable_get(:@right_boundary)).to be_nil
      expect(frame.instance_variable_get(:@top_boundary)).to be_nil
      expect(frame.instance_variable_get(:@bottom_boundary)).to be_nil
    end
  end

  describe '#contains_circle_completely?' do
    let(:frame) { create(:frame, center_x: 100, center_y: 100, width: 100, height: 100) }

    context 'when circle is completely inside' do
      let(:circle) { build(:circle, center_x: 100, center_y: 100, diameter: 20) }

      it 'returns true' do
        expect(frame.contains_circle_completely?(circle)).to be true
      end
    end

    context 'when circle extends outside' do
      let(:circle) { build(:circle, center_x: 145, center_y: 100, diameter: 20) }

      it 'returns false' do
        expect(frame.contains_circle_completely?(circle)).to be false
      end
    end
  end

  describe '#overlaps_with?' do
    let(:frame1) { create(:frame, center_x: 100, center_y: 100, width: 100, height: 100) }

    context 'when frames overlap' do
      let(:frame2) { build(:frame, center_x: 140, center_y: 100, width: 100, height: 100) }

      it 'returns true' do
        expect(frame1.overlaps_with?(frame2)).to be true
      end
    end

    context 'when frames touch exactly' do
      let(:frame2) { build(:frame, center_x: 200, center_y: 100, width: 100, height: 100) }

      it 'returns true' do
        expect(frame1.overlaps_with?(frame2)).to be true
      end
    end

    context 'when frames are separate' do
      let(:frame2) { create(:frame, center_x: 300, center_y: 100, width: 100, height: 100) }

      it 'returns false' do
        expect(frame1.overlaps_with?(frame2)).to be false
      end
    end
  end

  describe 'frame overlap validation' do
    it 'prevents creating overlapping frames' do
      create(:frame, center_x: 100, center_y: 100, width: 100, height: 100)
      overlapping_frame = build(:frame, center_x: 140, center_y: 100, width: 100, height: 100)

      expect(overlapping_frame).not_to be_valid
      expect(overlapping_frame.errors[:base]).to include('Frame overlaps or touches existing frame')
    end

    it 'allows non-overlapping frames' do
      create(:frame, center_x: 100, center_y: 100, width: 100, height: 100)
      separate_frame = build(:frame, center_x: 300, center_y: 100, width: 100, height: 100)

      expect(separate_frame).to be_valid
    end
  end
end
