# Frames and Circles API

RESTful API for managing frames and circles with geometric validation.

## Features

- Create and manage rectangular frames
- Add circles to frames with collision detection
- Geometric validations (no overlapping, containment rules)
- Query circles within radius
- Complete Swagger/OpenAPI documentation

## Tech Stack

- Ruby on Rails 8.0 (API-only)
- PostgreSQL 15
- Docker & Docker Compose
- RSpec (Testing)
- Swagger/OpenAPI (Documentation)

## Quick Start

### Prerequisites

- Docker 20.10+
- Docker Compose 2.0+

## Setup

### Clone repository
git clone git@github.com:YOUR_USERNAME/frames-circles-api.git
cd frames-circles-api

# Run setup (creates DB, runs migrations, generates Swagger)
docker-compose run --rm web bin/docker-setup

### Start
docker-compose up  
API available at: http://localhost:3000  
API docs at: http://localhost:3000/api-docs  
### Run Tests  
bashdocker-compose run --rm test  
### API Endpoints
#### Frames
POST /api/v1/frames - Create frame (optionally with circles)
```bash
{
  "frame": {
    "center_x": 100.0,
    "center_y": 100.0,
    "width": 200.0,
    "height": 200.0
  },
  "circles": [
    {
      "center_x": 80.0,
      "center_y": 80.0,
      "diameter": 20.0
    }
  ]
}
```

GET /api/v1/frames/:id - Get frame metrics  
DELETE /api/v1/frames/:id - Delete frame (if no circles)  
#### Circles
POST /api/v1/frames/:frame_id/circles - Add circle to frame  
GET /api/v1/circles?center_x=X&center_y=Y&radius=R&frame_id=ID - Query circles  
PUT /api/v1/circles/:id - Update circle position  
DELETE /api/v1/circles/:id - Delete circle  

## Validation Rules

Frames cannot overlap or touch
Circles must be completely inside their frame
Circles cannot touch other circles in the same frame
All dimensions must be positive
All measurements in centimeters with decimal precision

## Development
### Run migrations
docker-compose run --rm web bundle exec rails db:migrate

### Create seed data
docker-compose run --rm web bundle exec rails db:seed

### Run Rubocop
docker-compose run --rm web bundle exec rubocop

### Generate Swagger docs
docker-compose run --rm web bundle exec rake rswag:specs:swaggerize

## Architecture

Models: Frame and Circle with geometric validations  
Services: FrameCreator for complex operations  
Queries: Optimized spatial queries with bounding box filtering  
Controllers: Thin controllers following REST conventions  
Serializers: Consistent JSON response formatting  

## Testing
### Run all tests
docker-compose run --rm test

### Run specific test file
docker-compose run --rm test bundle exec rspec spec/models/frame_spec.rb

## Check coverage

```bash
cd coverage
# Open coverage report (if using WSL)
explorer.exe index.html

# Or on Linux
xdg-open index.html

# Or on Mac
open index.html
```
  
Current Coverage: 95.2%
## License
MIT

