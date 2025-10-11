# frozen_string_literal: true

require 'swagger_helper'

RSpec.describe 'api/v1/circles', type: :request do
  path '/api/v1/frames/{frame_id}/circles' do
    parameter name: :frame_id, in: :path, type: :integer, description: 'Frame ID'

    post 'Create a circle in a frame' do
      tags 'Circles'
      consumes 'application/json'
      produces 'application/json'
      description 'Creates a new circle within a frame. Circle must be completely inside frame boundaries and cannot touch or overlap other circles.'

      parameter name: :circle_data, in: :body, schema: {
        type: :object,
        properties: {
          circle: {
            type: :object,
            properties: {
              center_x: { type: :number, example: 100.0, description: 'X coordinate of circle center (cm)' },
              center_y: { type: :number, example: 100.0, description: 'Y coordinate of circle center (cm)' },
              diameter: { type: :number, example: 20.0, description: 'Circle diameter (cm)' }
            },
            required: %w[center_x center_y diameter]
          }
        },
        required: ['circle']
      }

      response '201', 'circle created successfully' do
        schema '$ref' => '#/components/schemas/circle'

        let(:frame) { create(:frame, center_x: 100, center_y: 100, width: 200, height: 200) }
        let(:frame_id) { frame.id }
        let(:circle_data) do
          {
            circle: {
              center_x: 120,
              center_y: 120,
              diameter: 40
            }
          }
        end

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['id']).to be_present
          expect(data['frame_id']).to eq(frame.id)
          expect(data['diameter']).to eq(40.0)
          expect(data['radius']).to eq(20.0)
        end
      end

      response '422', 'validation error' do
        schema '$ref' => '#/components/schemas/error'
        description 'Returns validation errors when circle violates business rules'

        let(:frame) { create(:frame, center_x: 100, center_y: 100, width: 100, height: 100) }
        let(:frame_id) { frame.id }
        let(:circle_data) do
          {
            circle: {
              center_x: 145,
              center_y: 100,
              diameter: 20
            }
          }
        end

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['errors']).to be_an(Array)
        end
      end

      response '404', 'frame not found' do
        schema '$ref' => '#/components/schemas/not_found_error'

        let(:frame_id) { 99999 }
        let(:circle_data) do
          {
            circle: {
              center_x: 100,
              center_y: 100,
              diameter: 20
            }
          }
        end

        run_test!
      end
    end
  end

  path '/api/v1/circles' do
    get 'Search circles within radius' do
      tags 'Circles'
      produces 'application/json'
      description 'Find all circles completely contained within a circular search area'

      parameter name: :center_x, in: :query, type: :number, required: true,
                description: 'X coordinate of search area center'
      parameter name: :center_y, in: :query, type: :number, required: true,
                description: 'Y coordinate of search area center'
      parameter name: :radius, in: :query, type: :number, required: true,
                description: 'Search radius'
      parameter name: :frame_id, in: :query, type: :integer, required: false,
                description: 'Optional frame ID to filter results'

      response '200', 'circles found successfully' do
        schema type: :array,
               items: { '$ref' => '#/components/schemas/circle' }

        let(:frame) { create(:frame, center_x: 100, center_y: 100, width: 400, height: 400) }
        let!(:circle_inside) { create(:circle, frame: frame, center_x: 110, center_y: 110, diameter: 10) }
        let!(:circle_outside) { create(:circle, frame: frame, center_x: 200, center_y: 200, diameter: 10) }

        let(:center_x) { 100 }
        let(:center_y) { 100 }
        let(:radius) { 50 }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data).to be_an(Array)
          expect(data.length).to eq(1)
          expect(data.first['id']).to eq(circle_inside.id)
        end
      end
    end
  end

  path '/api/v1/circles/{id}' do
    parameter name: :id, in: :path, type: :integer, description: 'Circle ID'

    put 'Update circle position' do
      tags 'Circles'
      consumes 'application/json'
      produces 'application/json'
      description 'Updates circle position. Diameter cannot be changed after creation and will be ignored if provided.'

      parameter name: :circle_data, in: :body, schema: {
        type: :object,
        properties: {
          circle: {
            type: :object,
            properties: {
              center_x: { type: :number, description: 'New X coordinate' },
              center_y: { type: :number, description: 'New Y coordinate' }
            }
          }
        },
        required: ['circle']
      }

      response '200', 'circle updated successfully' do
        schema '$ref' => '#/components/schemas/circle'

        let(:frame) { create(:frame, center_x: 100, center_y: 100, width: 200, height: 200) }
        let(:circle) { create(:circle, frame: frame, center_x: 80, center_y: 80, diameter: 20) }
        let(:id) { circle.id }
        let(:circle_data) do
          {
            circle: {
              center_x: 120,
              center_y: 120
            }
          }
        end

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['center_x']).to eq(120.0)
          expect(data['center_y']).to eq(120.0)
          expect(data['diameter']).to eq(20.0)
        end
      end

      response '422', 'validation error' do
        schema '$ref' => '#/components/schemas/error'
        description 'Returns validation errors when new position violates business rules'

        let(:frame) { create(:frame, center_x: 100, center_y: 100, width: 100, height: 100) }
        let(:circle) { create(:circle, frame: frame, center_x: 100, center_y: 100, diameter: 20) }
        let(:id) { circle.id }
        let(:circle_data) do
          {
            circle: {
              center_x: 145,
              center_y: 100
            }
          }
        end

        run_test!
      end

      response '404', 'circle not found' do
        schema '$ref' => '#/components/schemas/not_found_error'

        let(:id) { 99999 }
        let(:circle_data) do
          {
            circle: {
              center_x: 100,
              center_y: 100
            }
          }
        end

        run_test!
      end
    end

    delete 'Delete a circle' do
      tags 'Circles'
      description 'Permanently deletes a circle'

      response '204', 'circle deleted successfully' do
        let(:frame) { create(:frame) }
        let(:circle) { create(:circle, frame: frame) }
        let(:id) { circle.id }

        run_test!
      end

      response '404', 'circle not found' do
        schema '$ref' => '#/components/schemas/not_found_error'

        let(:id) { 99999 }

        run_test!
      end
    end
  end
end