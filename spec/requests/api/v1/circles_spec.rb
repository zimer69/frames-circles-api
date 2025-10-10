# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::Circles', type: :request do
  let(:frame) { create(:frame, center_x: 100, center_y: 100, width: 200, height: 200) }

  describe 'POST /api/v1/frames/:frame_id/circles' do
    let(:valid_params) do
      {
        circle: {
          center_x: 100,
          center_y: 100,
          diameter: 20
        }
      }
    end

    it 'creates a new circle' do
      expect do
        post "/api/v1/frames/#{frame.id}/circles", params: valid_params
      end.to change(Circle, :count).by(1)

      expect(response).to have_http_status(:created)
    end
  end

  describe 'GET /api/v1/circles' do
    let!(:circle1) { create(:circle, frame: frame, center_x: 110, center_y: 110, diameter: 10) }

    it 'returns circles within radius' do
      get '/api/v1/circles', params: {
        center_x: 100,
        center_y: 100,
        radius: 50
      }

      expect(response).to have_http_status(:ok)
    end
  end

  describe 'PUT /api/v1/circles/:id' do
    let!(:circle) { create(:circle, frame: frame, center_x: 80, center_y: 80, diameter: 20) }

    it 'updates the circle' do
      put "/api/v1/circles/#{circle.id}", params: {
        circle: { center_x: 120, center_y: 120 }
      }

      expect(response).to have_http_status(:ok)
    end
  end

  describe 'DELETE /api/v1/circles/:id' do
    let!(:circle) { create(:circle, frame: frame) }

    it 'deletes the circle' do
      expect do
        delete "/api/v1/circles/#{circle.id}"
      end.to change(Circle, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end
  end
end
