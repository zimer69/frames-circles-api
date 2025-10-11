# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::FrameCircles', type: :request do
  let(:frame) { create(:frame, center_x: 100, center_y: 100, width: 200, height: 200) }

  describe 'POST /api/v1/frames/:frame_id/circles' do
    let(:valid_params) do
      {
        circle: {
          center_x: 120,
          center_y: 120,
          diameter: 40
        }
      }
    end

    let(:invalid_params) do
      {
        circle: {
          center_x: nil,
          center_y: 50,
          diameter: 20
        }
      }
    end

    context 'with valid params' do
      it 'creates a new circle associated with the frame' do
        expect do
          post "/api/v1/frames/#{frame.id}/circles", params: valid_params
        end.to change(Circle, :count).by(1)

        expect(response).to have_http_status(:created)

        json = response.parsed_body
        expect(json['center_x']).to eq(120)
        expect(json['center_y']).to eq(120)
        expect(json['diameter']).to eq(40)
        expect(json['frame_id']).to eq(frame.id)
      end
    end

    context 'with invalid params' do
      it 'does not create a circle and returns validation errors' do
        expect do
          post "/api/v1/frames/#{frame.id}/circles", params: invalid_params
        end.not_to change(Circle, :count)

        expect(response).to have_http_status(:unprocessable_entity)

        json = response.parsed_body
        expect(json['errors']).to be_present
        expect(json['errors']).to all(be_a(String))
      end
    end

    context 'with non-existing frame' do
      it 'returns not found error' do
        post '/api/v1/frames/99999/circles', params: valid_params

        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
