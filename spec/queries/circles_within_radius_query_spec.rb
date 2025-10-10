# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CirclesWithinRadiusQuery do
  let(:frame) { create(:frame, center_x: 100, center_y: 100, width: 400, height: 400) }

  let!(:circle_inside) do
    create(:circle, frame: frame, center_x: 110, center_y: 110, diameter: 10)
  end

  let!(:circle_on_edge) do
    create(:circle, frame: frame, center_x: 130, center_y: 100, diameter: 10)
  end

  let!(:circle_outside) do
    create(:circle, frame: frame, center_x: 200, center_y: 200, diameter: 10)
  end

  describe '#call' do
    context 'with moderate radius' do
      it 'returns only circles completely within radius' do
        query = described_class.new(
          center_x: 100,
          center_y: 100,
          radius: 50
        )

        results = query.call

        expect(results).to include(circle_inside, circle_on_edge)
        expect(results).not_to include(circle_outside)
      end
    end

    context 'with small radius' do
      it 'returns only very close circles' do
        query = described_class.new(
          center_x: 100,
          center_y: 100,
          radius: 20
        )

        results = query.call

        expect(results).to include(circle_inside)
        expect(results).not_to include(circle_on_edge, circle_outside)
      end
    end

    context 'with frame_id filter' do
      let(:other_frame) { create(:frame, center_x: 1000, center_y: 1000, width: 400, height: 400) }
      let!(:other_circle) do
        create(:circle, frame: other_frame, center_x: 1010, center_y: 1010, diameter: 10)
      end

      it 'filters by frame_id' do
        query = described_class.new(
          center_x: 100,
          center_y: 100,
          radius: 50,
          frame_id: frame.id
        )

        results = query.call

        expect(results.map(&:frame_id).uniq).to eq([frame.id])
        expect(results).not_to include(other_circle)
      end
    end

    context 'with no circles in radius' do
      it 'returns empty array' do
        query = described_class.new(
          center_x: 1000,
          center_y: 1000,
          radius: 10
        )

        results = query.call

        expect(results).to be_empty
      end
    end
  end
end
