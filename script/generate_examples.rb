#!/usr/bin/env ruby
# frozen_string_literal: true

require 'bundler/setup'
require 'active_record'
require 'active_job'
require_relative '../lib/blast_radius'

# Setup ActiveJob
ActiveJob::Base.queue_adapter = :test
ActiveJob::Base.logger = Logger.new(nil)

class DestroyAssociationAsyncJob < ActiveJob::Base
  def perform(owner_model_name:, owner_id:, association_class:, association_ids:, association_primary_key_column:,
              ensuring_owner_was_method:)
  end
end

ActiveRecord::Base.destroy_association_async_job = DestroyAssociationAsyncJob

# Setup database
ActiveRecord::Base.establish_connection(
  adapter: 'sqlite3',
  database: ':memory:'
)

# Create tables
ActiveRecord::Schema.define do
  # User domain
  create_table :users, force: true do |t|
    t.string :name
    t.string :email
    t.timestamps
  end

  create_table :profiles, force: true do |t|
    t.integer :user_id
    t.string :bio
    t.timestamps
  end

  create_table :sessions, force: true do |t|
    t.integer :user_id
    t.string :token
    t.timestamps
  end

  create_table :login_histories, force: true do |t|
    t.integer :user_id
    t.string :ip_address
    t.timestamps
  end

  # Blog/Forum domain
  create_table :blogs, force: true do |t|
    t.integer :user_id
    t.string :title
    t.timestamps
  end

  create_table :articles, force: true do |t|
    t.integer :blog_id
    t.string :title
    t.timestamps
  end

  create_table :article_comments, force: true do |t|
    t.integer :article_id
    t.integer :user_id
    t.string :body
    t.timestamps
  end

  create_table :article_reactions, force: true do |t|
    t.integer :article_comment_id
    t.string :emoji
    t.timestamps
  end

  create_table :article_tags, force: true do |t|
    t.integer :article_id
    t.integer :tag_id
    t.timestamps
  end

  create_table :tags, force: true do |t|
    t.string :name
    t.timestamps
  end

  # E-commerce domain
  create_table :stores, force: true do |t|
    t.integer :user_id
    t.string :name
    t.timestamps
  end

  create_table :products, force: true do |t|
    t.integer :store_id
    t.string :name
    t.timestamps
  end

  create_table :product_images, force: true do |t|
    t.integer :product_id
    t.string :url
    t.timestamps
  end

  create_table :product_reviews, force: true do |t|
    t.integer :product_id
    t.integer :user_id
    t.string :body
    t.timestamps
  end

  create_table :review_replies, force: true do |t|
    t.integer :product_review_id
    t.string :body
    t.timestamps
  end

  create_table :orders, force: true do |t|
    t.integer :user_id
    t.integer :store_id
    t.timestamps
  end

  create_table :order_items, force: true do |t|
    t.integer :order_id
    t.integer :product_id
    t.integer :quantity
    t.timestamps
  end

  create_table :payments, force: true do |t|
    t.integer :order_id
    t.string :status
    t.timestamps
  end

  create_table :payment_refunds, force: true do |t|
    t.integer :payment_id
    t.decimal :amount
    t.timestamps
  end

  create_table :shipments, force: true do |t|
    t.integer :order_id
    t.string :tracking_number
    t.timestamps
  end

  create_table :shipment_events, force: true do |t|
    t.integer :shipment_id
    t.string :status
    t.timestamps
  end

  # Media domain
  create_table :albums, force: true do |t|
    t.integer :user_id
    t.string :title
    t.timestamps
  end

  create_table :photos, force: true do |t|
    t.integer :album_id
    t.string :url
    t.timestamps
  end

  create_table :photo_comments, force: true do |t|
    t.integer :photo_id
    t.integer :user_id
    t.string :body
    t.timestamps
  end

  create_table :photo_likes, force: true do |t|
    t.integer :photo_id
    t.integer :user_id
    t.timestamps
  end

  create_table :videos, force: true do |t|
    t.integer :user_id
    t.string :url
    t.timestamps
  end

  create_table :video_comments, force: true do |t|
    t.integer :video_id
    t.integer :user_id
    t.string :body
    t.timestamps
  end

  # Notification domain
  create_table :notifications, force: true do |t|
    t.integer :user_id
    t.string :message
    t.timestamps
  end

  create_table :email_subscriptions, force: true do |t|
    t.integer :user_id
    t.string :email
    t.timestamps
  end

  create_table :email_logs, force: true do |t|
    t.integer :email_subscription_id
    t.string :subject
    t.timestamps
  end
end

# Define models
# User domain
class User < ActiveRecord::Base
  has_one :profile, dependent: :destroy
  has_many :sessions, dependent: :delete_all
  has_many :login_histories, dependent: :delete_all
  has_many :blogs, dependent: :destroy
  has_many :stores, dependent: :destroy
  has_many :orders, dependent: :destroy
  has_many :albums, dependent: :destroy
  has_many :videos, dependent: :destroy
  has_many :notifications, dependent: :destroy_async
  has_many :email_subscriptions, dependent: :destroy
end

class Profile < ActiveRecord::Base
  belongs_to :user
end

class Session < ActiveRecord::Base
  belongs_to :user
end

class LoginHistory < ActiveRecord::Base
  belongs_to :user
end

# Blog/Forum domain
class Blog < ActiveRecord::Base
  belongs_to :user
  has_many :articles, dependent: :destroy
end

class Article < ActiveRecord::Base
  belongs_to :blog
  has_many :article_comments, dependent: :destroy
  has_many :article_tags, dependent: :delete_all
end

class ArticleComment < ActiveRecord::Base
  belongs_to :article
  belongs_to :user, optional: true
  has_many :article_reactions, dependent: :destroy
end

class ArticleReaction < ActiveRecord::Base
  belongs_to :article_comment
end

class ArticleTag < ActiveRecord::Base
  belongs_to :article
  belongs_to :tag
end

class Tag < ActiveRecord::Base
  has_many :article_tags, dependent: :destroy
end

# E-commerce domain
class Store < ActiveRecord::Base
  belongs_to :user
  has_many :products, dependent: :destroy
  has_many :orders, dependent: :destroy
end

class Product < ActiveRecord::Base
  belongs_to :store
  has_many :product_images, dependent: :delete_all
  has_many :product_reviews, dependent: :destroy
  has_many :order_items, dependent: :restrict_with_exception
end

class ProductImage < ActiveRecord::Base
  belongs_to :product
end

class ProductReview < ActiveRecord::Base
  belongs_to :product
  belongs_to :user, optional: true
  has_many :review_replies, dependent: :destroy
end

class ReviewReply < ActiveRecord::Base
  belongs_to :product_review
end

class Order < ActiveRecord::Base
  belongs_to :user
  belongs_to :store
  has_many :order_items, dependent: :destroy
  has_many :payments, dependent: :destroy
  has_many :shipments, dependent: :destroy
end

class OrderItem < ActiveRecord::Base
  belongs_to :order
  belongs_to :product
end

class Payment < ActiveRecord::Base
  belongs_to :order
  has_many :payment_refunds, dependent: :destroy
end

class PaymentRefund < ActiveRecord::Base
  belongs_to :payment
end

class Shipment < ActiveRecord::Base
  belongs_to :order
  has_many :shipment_events, dependent: :delete_all
end

class ShipmentEvent < ActiveRecord::Base
  belongs_to :shipment
end

# Media domain
class Album < ActiveRecord::Base
  belongs_to :user
  has_many :photos, dependent: :destroy
end

class Photo < ActiveRecord::Base
  belongs_to :album
  has_many :photo_comments, dependent: :destroy
  has_many :photo_likes, dependent: :delete_all
end

class PhotoComment < ActiveRecord::Base
  belongs_to :photo
  belongs_to :user, optional: true
end

class PhotoLike < ActiveRecord::Base
  belongs_to :photo
  belongs_to :user, optional: true
end

class Video < ActiveRecord::Base
  belongs_to :user
  has_many :video_comments, dependent: :destroy
end

class VideoComment < ActiveRecord::Base
  belongs_to :video
  belongs_to :user, optional: true
end

# Notification domain
class Notification < ActiveRecord::Base
  belongs_to :user
end

class EmailSubscription < ActiveRecord::Base
  belongs_to :user
  has_many :email_logs, dependent: :delete_all
end

class EmailLog < ActiveRecord::Base
  belongs_to :email_subscription
end

# Generate examples
puts 'Generating examples...'

# Use User as root for complex tree with many branches
tree = BlastRadius::DependencyTree.new.build(User)

# Text format
File.write('examples/text_output.txt', BlastRadius::Formatters::TextFormatter.new.format(tree))
puts '✓ Generated text_output.txt'

# Mermaid format
mermaid_content = <<~MD
  # BlastRadius Example - Mermaid Format

  This is an example of cascade deletion visualization in Mermaid format.

  ```mermaid
  #{BlastRadius::Formatters::MermaidFormatter.new.format(tree)}
  ```

  ## How to Use

  Copy the Mermaid code block above and paste it into:
  - GitHub README.md or issues
  - GitLab documentation
  - Mermaid Live Editor: https://mermaid.live/

  The diagram will render automatically showing the cascade deletion relationships.
MD
File.write('examples/mermaid_output.md', mermaid_content)
puts '✓ Generated mermaid_output.md'

# JSON format
File.write('examples/json_output.json', BlastRadius::Formatters::JsonFormatter.new.format(tree))
puts '✓ Generated json_output.json'

# DOT format
File.write('examples/dot_output.dot', BlastRadius::Formatters::DotFormatter.new.format(tree))
puts '✓ Generated dot_output.dot'

# HTML format
File.write('examples/html_output.html', BlastRadius::Formatters::HtmlFormatter.new.format(tree))
puts '✓ Generated html_output.html'

puts "\nAll examples generated successfully!"
puts 'Open examples/html_output.html in a browser to see the interactive ER diagram.'
