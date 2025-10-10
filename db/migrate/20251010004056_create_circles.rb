class CreateCircles < ActiveRecord::Migration[8.0]
  def change
    create_table :circles do |t|
      t.references :frame, null: false, foreign_key: { on_delete: :restrict }, index: true
      t.decimal :center_x, precision: 12, scale: 4, null: false
      t.decimal :center_y, precision: 12, scale: 4, null: false
      t.decimal :diameter, precision: 12, scale: 4, null: false

      t.timestamps

      t.index [:frame_id, :center_x, :center_y], name: 'index_circles_on_frame_and_center'
      t.index [:center_x, :center_y, :diameter], name: 'index_circles_on_spatial_data'
    end

    execute <<-SQL
      ALTER TABLE circles
      ADD CONSTRAINT circles_diameter_positive CHECK (diameter > 0);
    SQL
  end
end
