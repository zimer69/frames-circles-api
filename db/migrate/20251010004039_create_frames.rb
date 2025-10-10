class CreateFrames < ActiveRecord::Migration[8.0]
  def change
    create_table :frames do |t|
      t.decimal :center_x, precision: 12, scale: 4, null: false
      t.decimal :center_y, precision: 12, scale: 4, null: false
      t.decimal :width, precision: 12, scale: 4, null: false
      t.decimal :height, precision: 12, scale: 4, null: false

      t.timestamps

      t.index [:center_x, :center_y], name: 'index_frames_on_center'
    end

    execute <<-SQL
      ALTER TABLE frames
      ADD CONSTRAINT frames_width_positive CHECK (width > 0),
      ADD CONSTRAINT frames_height_positive CHECK (height > 0);
    SQL
  end
end