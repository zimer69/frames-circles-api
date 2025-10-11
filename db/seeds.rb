# frozen_string_literal: true

Rails.logger.debug 'Resetting database...'

# Drop all tables and recreate them
ActiveRecord::Tasks::DatabaseTasks.drop_current
ActiveRecord::Tasks::DatabaseTasks.create_current
ActiveRecord::Tasks::DatabaseTasks.load_schema_current

Rails.logger.debug 'Database reset complete. Creating sample data...'

frame1 = Frame.create!(
  center_x: 100,
  center_y: 100,
  width: 200,
  height: 200
)

frame1.circles.create!([
                         { center_x: 80, center_y: 80, diameter: 20 },
                         { center_x: 120, center_y: 120, diameter: 25 },
                         { center_x: 80, center_y: 120, diameter: 15 }
                       ])

Rails.logger.debug { "Created Frame 1 with #{frame1.circles.count} circles" }

frame2 = Frame.create!(
  center_x: 700,
  center_y: 700,
  width: 800,
  height: 800
)

30.times do |i|
  x = 400 + ((i % 6) * 100)
  y = 400 + ((i / 6) * 100)
  frame2.circles.create!(
    center_x: x,
    center_y: y,
    diameter: 40
  )
end

Rails.logger.debug { "Created Frame 2 with #{frame2.circles.count} circles" }

Rails.logger.debug "\n✅ Seed data created successfully!"
Rails.logger.debug { "Total Frames: #{Frame.count}" }
Rails.logger.debug { "Total Circles: #{Circle.count}" }
