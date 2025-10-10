# frozen_string_literal: true

require 'rails_helper'

RSpec.describe FrameCreator do
  describe '#call' do
    context 'with valid frame parameters' do
      let(:frame_params) do
        {
          center_x: 100,
          center_y: 100,
          width: 200,
          height: 200
        }
      end

      it 'creates a frame successfully' do
        result = described_class.new(frame_params).call

        expect(result.success?).to be true
        expect(result.frame).to be_persisted
        expect(result.errors).to be_empty
      end

      it 'returns a frame with correct attributes' do
        result = described_class.new(frame_params).call

        expect(result.frame.center_x).to eq(100)
        expect(result.frame.center_y).to eq(100)
        expect(result.frame.width).to eq(200)
        expect(result.frame.height).to eq(200)
      end
    end

    context 'with invalid frame parameters' do
      let(:frame_params) do
        {
          center_x: 100,
          center_y: 100,
          width: -10,
          height: 200
        }
      end

      it 'returns failure with errors' do
        result = described_class.new(frame_params).call

        expect(result.success?).to be false
        expect(result.frame).to be_nil
        expect(result.errors).not_to be_empty
      end
    end

    context 'with valid frame and circles' do
      let(:frame_params) do
        {
          center_x: 100,
          center_y: 100,
          width: 200,
          height: 200
        }
      end

      let(:circles_params) do
        [
          { center_x: 80, center_y: 80, diameter: 20 },
          { center_x: 120, center_y: 120, diameter: 20 }
        ]
      end

      it 'creates frame with circles' do
        result = described_class.new(frame_params, circles_params).call

        expect(result.success?).to be true
        expect(result.frame.circles.count).to eq(2)
      end
    end

    context 'with invalid circles' do
      let(:frame_params) do
        {
          center_x: 100,
          center_y: 100,
          width: 200,
          height: 200
        }
      end

      let(:circles_params) do
        [
          { center_x: 80, center_y: 80, diameter: 20 },
          { center_x: 81, center_y: 81, diameter: 20 } # Overlapping
        ]
      end

      it 'rolls back transaction and returns errors' do
        expect do
          result = described_class.new(frame_params, circles_params).call
          expect(result.success?).to be false
          expect(result.errors).not_to be_empty
        end.not_to change(Frame, :count)
      end
    end

    context 'with circle outside frame boundaries' do
      let(:frame_params) do
        {
          center_x: 100,
          center_y: 100,
          width: 100,
          height: 100
        }
      end

      let(:circles_params) do
        [
          { center_x: 190, center_y: 100, diameter: 40 } # Extends outside
        ]
      end

      it 'rolls back and returns errors' do
        result = described_class.new(frame_params, circles_params).call

        expect(result.success?).to be false
        expect(Frame.count).to eq(0)
      end
    end
  end
end
