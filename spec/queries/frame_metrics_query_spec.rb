# frozen_string_literal: true

require 'rails_helper'

RSpec.describe FrameMetricsQuery do
  let(:frame) { create(:frame, center_x: 100, center_y: 100, width: 200, height: 200) }

  describe '#call' do
    context 'with no circles' do
      it 'returns frame data with nil positions' do
        result = described_class.new(frame).call

        expect(result[:center_x]).to eq(100)
        expect(result[:center_y]).to eq(100)
        expect(result[:width]).to eq(200)
        expect(result[:height]).to eq(200)
        expect(result[:total_circles]).to eq(0)
        expect(result[:highest_circle]).to be_nil
        expect(result[:lowest_circle]).to be_nil
        expect(result[:leftmost_circle]).to be_nil
        expect(result[:rightmost_circle]).to be_nil
      end
    end

    context 'with multiple circles' do
      let!(:top_circle) do
        create(:circle, frame: frame, center_x: 100, center_y: 150, diameter: 10)
      end

      let!(:bottom_circle) do
        create(:circle, frame: frame, center_x: 100, center_y: 50, diameter: 10)
      end

      let!(:left_circle) do
        create(:circle, frame: frame, center_x: 50, center_y: 100, diameter: 10)
      end

      let!(:right_circle) do
        create(:circle, frame: frame, center_x: 150, center_y: 100, diameter: 10)
      end

      it 'returns correct metrics' do
        result = described_class.new(frame).call

        expect(result[:total_circles]).to eq(4)
        expect(result[:highest_circle]).to eq({ x: 100, y: 150 })
        expect(result[:lowest_circle]).to eq({ x: 100, y: 50 })
        expect(result[:leftmost_circle]).to eq({ x: 50, y: 100 })
        expect(result[:rightmost_circle]).to eq({ x: 150, y: 100 })
      end
    end

    context 'with single circle' do
      let!(:circle) { create(:circle, frame: frame, center_x: 100, center_y: 100, diameter: 10) }

      it 'returns same circle for all positions' do
        result = described_class.new(frame).call

        expect(result[:total_circles]).to eq(1)
        expect(result[:highest_circle]).to eq({ x: 100, y: 100 })
        expect(result[:lowest_circle]).to eq({ x: 100, y: 100 })
        expect(result[:leftmost_circle]).to eq({ x: 100, y: 100 })
        expect(result[:rightmost_circle]).to eq({ x: 100, y: 100 })
      end
    end
  end
end
