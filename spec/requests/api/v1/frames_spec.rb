# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::Frames', type: :request do
  describe 'POST /api/v1/frames' do
    context 'with valid parameters' do
      let(:valid_params) do
        {
          frame: {
            center_x: 100,
            center_y: 100,
            width: 200,
            height: 150
          }
        }
      end

      it 'creates a new frame' do
        expect do
          post '/api/v1/frames', params: valid_params
        end.to change(Frame, :count).by(1)

        expect(response).to have_http_status(:created)
      end
    end

    context 'with nested circles' do
      let(:params_with_circles) do
        {
          frame: {
            center_x: 100,
            center_y: 100,
            width: 200,
            height: 200
          },
          circles: [
            { center_x: 80, center_y: 80, diameter: 20 },
            { center_x: 120, center_y: 120, diameter: 20 }
          ]
        }
      end

      it 'creates frame with circles' do
        expect do
          post '/api/v1/frames', params: params_with_circles
        end.to change(Frame, :count).by(1)
                                    .and change(Circle, :count).by(2)

        expect(response).to have_http_status(:created)
      end
    end
  end

  describe 'GET /api/v1/frames/:id' do
    let(:frame) { create(:frame, center_x: 100, center_y: 100, width: 200, height: 200) }

    it 'returns frame metrics' do
      get "/api/v1/frames/#{frame.id}"

      expect(response).to have_http_status(:ok)
      json = response.parsed_body
      expect(json['total_circles']).to eq(0)
    end
  end

  describe 'DELETE /api/v1/frames/:id' do
    context 'when frame has no circles' do
      let(:frame) { create(:frame) }

      it 'deletes the frame' do
        delete "/api/v1/frames/#{frame.id}"
        expect(response).to have_http_status(:no_content)
      end
    end
  end
end
