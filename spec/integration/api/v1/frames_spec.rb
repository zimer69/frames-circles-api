# frozen_string_literal: true

require 'swagger_helper'

RSpec.describe 'api/v1/frames', type: :request do
  path '/api/v1/frames' do
    post 'Create a new frame' do
      tags 'Frames'
      consumes 'application/json'
      produces 'application/json'
      description 'Creates a new frame with optional circles. Frames cannot overlap with existing frames.'

      parameter name: :frame_data, in: :body, schema: {
        type: :object,
        properties: {
          frame: {
            type: :object,
            properties: {
              center_x: { type: :number, example: 100.0, description: 'X coordinate of frame center (cm)' },
              center_y: { type: :number, example: 100.0, description: 'Y coordinate of frame center (cm)' },
              width: { type: :number, example: 200.0, description: 'Frame width (cm)' },
              height: { type: :number, example: 200.0, description: 'Frame height (cm)' }
            },
            required: %w[center_x center_y width height]
          },
          circles: {
            type: :array,
            items: {
              type: :object,
              properties: {
                center_x: { type: :number, example: 110.0 },
                center_y: { type: :number, example: 110.0 },
                diameter: { type: :number, example: 20.0 }
              },
              required: %w[center_x center_y diameter]
            },
            description: 'Optional array of circles to create with the frame'
          }
        },
        required: ['frame']
      }

      response '201', 'frame created successfully' do
        schema '$ref' => '#/components/schemas/frame'

        let(:frame_data) do
          {
            frame: {
              center_x: 100,
              center_y: 100,
              width: 200,
              height: 150
            }
          }
        end

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['id']).to be_present
          expect(data['center_x']).to eq(100.0)
          expect(data['circles_count']).to eq(0)
        end
      end

      response '201', 'frame created with circles' do
        schema '$ref' => '#/components/schemas/frame'

        let(:frame_data) do
          {
            frame: {
              center_x: 500,
              center_y: 500,
              width: 200,
              height: 200
            },
            circles: [
              { center_x: 480, center_y: 480, diameter: 20 },
              { center_x: 520, center_y: 520, diameter: 20 }
            ]
          }
        end

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['circles_count']).to eq(2)
        end
      end

      response '422', 'validation error' do
        schema '$ref' => '#/components/schemas/error'
        description 'Returns validation errors for invalid parameters or business rule violations'

        let(:frame_data) do
          {
            frame: {
              center_x: 100,
              center_y: 100,
              width: -10,
              height: 200
            }
          }
        end

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['errors']).to be_an(Array)
        end
      end
    end
  end

  path '/api/v1/frames/{id}' do
    parameter name: :id, in: :path, type: :integer, description: 'Frame ID'

    get 'Retrieve frame metrics' do
      tags 'Frames'
      produces 'application/json'
      description 'Returns detailed metrics about a frame including positions of extreme circles'

      response '200', 'frame metrics retrieved successfully' do
        schema '$ref' => '#/components/schemas/frame_metrics'

        let(:frame) { create(:frame, center_x: 100, center_y: 100, width: 200, height: 200) }
        let(:id) { frame.id }

        before do
          create(:circle, frame: frame, center_x: 80, center_y: 150, diameter: 10)
          create(:circle, frame: frame, center_x: 120, center_y: 50, diameter: 10)
          create(:circle, frame: frame, center_x: 50, center_y: 100, diameter: 10)
          create(:circle, frame: frame, center_x: 150, center_y: 100, diameter: 10)
        end

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['total_circles']).to eq(4)
          expect(data['highest_circle']['y']).to eq(150.0)
          expect(data['leftmost_circle']['x']).to eq(50.0)
        end
      end

      response '404', 'frame not found' do
        schema '$ref' => '#/components/schemas/not_found_error'

        let(:id) { 99999 }

        run_test!
      end
    end

    delete 'Delete a frame' do
      tags 'Frames'
      produces 'application/json'
      description 'Deletes a frame. Cannot delete frames that have circles.'

      response '204', 'frame deleted successfully' do
        let(:frame) { create(:frame) }
        let(:id) { frame.id }

        run_test!
      end

      response '422', 'cannot delete frame with circles' do
        schema type: :object,
               properties: {
                 error: { type: :string, example: 'Cannot delete frame with associated circles' }
               }

        let!(:frame) { create(:frame, center_x: 500, center_y: 500, width: 200, height: 200) }
        let!(:circle1) { create(:circle, frame: frame, center_x: 480, center_y: 480, diameter: 20) }
        let(:id) { frame.id }

        run_test!
      end
    end
  end
end