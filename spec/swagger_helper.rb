# frozen_string_literal: true

require 'spec_helper'

ENV['RAILS_ENV'] ||= 'test'
require_relative '../config/environment'

RSpec.configure do |config|
  config.openapi_root = Rails.root.join('swagger').to_s

  config.openapi_specs = {
    'v1/swagger.yaml' => {
      openapi: '3.0.1',
      info: {
        title: 'Frames and Circles API',
        version: 'v1',
        description: 'RESTful API for managing frames and circles with geometric validation. All measurements are in centimeters with decimal precision.'
      },
      paths: {},
      servers: [
        {
          url: 'http://localhost:3000',
          description: 'Development server'
        },
        {
          url: 'http://{defaultHost}',
          variables: {
            defaultHost: {
              default: 'api.example.com'
            }
          },
          description: 'Production server'
        }
      ],
      components: {
        schemas: {
          frame: {
            type: :object,
            properties: {
              id: { type: :integer, example: 1 },
              center_x: { type: :number, format: :float, example: 100.0,
                          description: 'X coordinate of frame center (cm)' },
              center_y: { type: :number, format: :float, example: 100.0,
                          description: 'Y coordinate of frame center (cm)' },
              width: { type: :number, format: :float, example: 200.0, description: 'Frame width (cm)' },
              height: { type: :number, format: :float, example: 200.0, description: 'Frame height (cm)' },
              circles_count: { type: :integer, example: 3, description: 'Number of circles in this frame' },
              created_at: { type: :string, format: 'date-time' },
              updated_at: { type: :string, format: 'date-time' }
            },
            required: %w[id center_x center_y width height]
          },
          circle: {
            type: :object,
            properties: {
              id: { type: :integer, example: 1 },
              frame_id: { type: :integer, example: 1, description: 'ID of the parent frame' },
              center_x: { type: :number, format: :float, example: 110.0,
                          description: 'X coordinate of circle center (cm)' },
              center_y: { type: :number, format: :float, example: 110.0,
                          description: 'Y coordinate of circle center (cm)' },
              diameter: { type: :number, format: :float, example: 20.0, description: 'Circle diameter (cm)' },
              radius: { type: :number, format: :float, example: 10.0, description: 'Circle radius (cm)' },
              created_at: { type: :string, format: 'date-time' },
              updated_at: { type: :string, format: 'date-time' }
            },
            required: %w[id frame_id center_x center_y diameter]
          },
          frame_metrics: {
            type: :object,
            properties: {
              center_x: { type: :number, format: :float, example: 100.0 },
              center_y: { type: :number, format: :float, example: 100.0 },
              width: { type: :number, format: :float, example: 200.0 },
              height: { type: :number, format: :float, example: 200.0 },
              total_circles: { type: :integer, example: 4, description: 'Total number of circles in frame' },
              highest_circle: {
                type: :object,
                nullable: true,
                properties: {
                  x: { type: :number, format: :float },
                  y: { type: :number, format: :float }
                },
                description: 'Position of circle with highest Y coordinate'
              },
              lowest_circle: {
                type: :object,
                nullable: true,
                properties: {
                  x: { type: :number, format: :float },
                  y: { type: :number, format: :float }
                },
                description: 'Position of circle with lowest Y coordinate'
              },
              leftmost_circle: {
                type: :object,
                nullable: true,
                properties: {
                  x: { type: :number, format: :float },
                  y: { type: :number, format: :float }
                },
                description: 'Position of circle with lowest X coordinate'
              },
              rightmost_circle: {
                type: :object,
                nullable: true,
                properties: {
                  x: { type: :number, format: :float },
                  y: { type: :number, format: :float }
                },
                description: 'Position of circle with highest X coordinate'
              }
            }
          },
          error: {
            type: :object,
            properties: {
              errors: {
                type: :array,
                items: { type: :string },
                example: ['Frame overlaps or touches existing frame']
              }
            }
          },
          not_found_error: {
            type: :object,
            properties: {
              error: {
                type: :string,
                example: "Couldn't find Frame with 'id'=999"
              }
            }
          },
          bad_request_error: {
            type: :object,
            properties: {
              error: {
                type: :string,
                example: 'Missing required parameters: center_x, center_y'
              }
            }
          }
        }
      }
    }
  }

  config.openapi_format = :yaml
end
