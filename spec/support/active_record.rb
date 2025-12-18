# frozen_string_literal: true

require 'active_record'
require 'active_job'

# Setup ActiveJob test adapter
ActiveJob::Base.queue_adapter = :test
ActiveJob::Base.logger = Logger.new(nil)

# Define destroy association async job for ActiveRecord
class DestroyAssociationAsyncJob < ActiveJob::Base
  def perform(owner_model_name:, owner_id:, association_class:, association_ids:, association_primary_key_column:,
              ensuring_owner_was_method:)
    # This is a simplified version for testing purposes
  end
end

# Configure ActiveRecord to use the async job
ActiveRecord::Base.destroy_association_async_job = DestroyAssociationAsyncJob

# Setup in-memory SQLite database for testing
ActiveRecord::Base.establish_connection(
  adapter: 'sqlite3',
  database: ':memory:'
)

# Suppress migration output during tests
ActiveRecord::Migration.verbose = false

# Create test tables
ActiveRecord::Schema.define do
  create_table :users, force: true do |t|
    t.string :name
    t.timestamps
  end

  create_table :posts, force: true do |t|
    t.integer :user_id
    t.string :title
    t.timestamps
  end

  create_table :comments, force: true do |t|
    t.integer :post_id
    t.integer :user_id
    t.string :content
    t.timestamps
  end

  create_table :likes, force: true do |t|
    t.integer :post_id
    t.timestamps
  end

  create_table :reactions, force: true do |t|
    t.integer :comment_id
    t.string :emoji
    t.timestamps
  end

  create_table :profiles, force: true do |t|
    t.integer :user_id
    t.string :bio
    t.timestamps
  end

  create_table :notifications, force: true do |t|
    t.integer :user_id
    t.string :message
    t.timestamps
  end
end

# Define test models
class User < ActiveRecord::Base
  has_many :posts, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_one :profile, dependent: :destroy
  has_many :notifications, dependent: :destroy_async
end

class Post < ActiveRecord::Base
  belongs_to :user
  has_many :comments, dependent: :destroy
  has_many :likes, dependent: :delete_all
end

class Comment < ActiveRecord::Base
  belongs_to :post
  belongs_to :user
  has_many :reactions, dependent: :destroy
end

class Like < ActiveRecord::Base
  belongs_to :post
end

class Reaction < ActiveRecord::Base
  belongs_to :comment
end

class Profile < ActiveRecord::Base
  belongs_to :user
end

class Notification < ActiveRecord::Base
  belongs_to :user
end
