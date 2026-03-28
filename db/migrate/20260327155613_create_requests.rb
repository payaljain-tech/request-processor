class CreateRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :requests do |t|
      t.string :idempotency_key
      t.string :status
      t.jsonb :payload
      t.text :result
      t.integer :retry_count
      t.datetime :processed_at

      t.timestamps

      add_index :requests, :idempotency_key, unique: true
    end
  end
end
