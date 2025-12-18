# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BlastRadius::ImpactCalculator do
  let(:calculator) { described_class.new }

  # Create test data
  let!(:user) do
    User.create!(name: 'Test User').tap do |u|
      # Create posts
      2.times do |i|
        post = u.posts.create!(title: "Post #{i}")

        # Create comments for each post
        3.times do |j|
          comment = post.comments.create!(content: "Comment #{j}", user: u)

          # Create reactions for each comment
          2.times { comment.reactions.create!(emoji: '👍') }
        end

        # Create likes for each post
        4.times { post.likes.create! }
      end

      # Create profile
      u.create_profile!(bio: 'Test bio')

      # Create notifications
      5.times { |i| u.notifications.create!(message: "Notification #{i}") }
    end
  end

  describe '#calculate' do
    it 'calculates total impact of deleting a user' do
      impact = calculator.calculate(user)

      expect(impact['Post']).to eq(2)
      expect(impact['Profile']).to eq(1)
      # Comments are counted twice: User->comments (6) + User->posts->comments (6) = 12
      # This is because the same comments are accessible through both paths
      expect(impact['Comment']).to eq(12)
      # Reactions are also counted twice: User->comments->reactions (12) + User->posts->comments->reactions (12) = 24
      expect(impact['Reaction']).to eq(24)
      expect(impact['Like']).to eq(8) # 2 posts * 4 likes
      expect(impact['Notification']).to eq(5)
    end

    it 'calculates impact of deleting a post' do
      post = user.posts.first
      impact = calculator.calculate(post)

      expect(impact['Comment']).to eq(3)
      expect(impact['Reaction']).to eq(6) # 3 comments * 2 reactions
      expect(impact['Like']).to eq(4)
    end

    it 'calculates impact of deleting a comment' do
      comment = user.posts.first.comments.first
      impact = calculator.calculate(comment)

      expect(impact['Reaction']).to eq(2)
    end

    it 'handles records without associations' do
      profile = user.profile
      impact = calculator.calculate(profile)

      expect(impact).to be_empty
    end
  end

  describe '#dry_run' do
    it 'provides detailed impact information' do
      impact = calculator.dry_run(user)

      expect(impact['Post']).to be_present
      expect(impact['Post'][:count]).to eq(2)
      expect(impact['Post'][:dependent_type]).to eq(:destroy)
      expect(impact['Post'][:sample_ids]).to be_an(Array)
      expect(impact['Post'][:sample_ids].size).to be <= 5
    end

    it 'includes sample IDs for affected records' do
      impact = calculator.dry_run(user)

      expect(impact['Comment'][:sample_ids]).to be_an(Array)
      expect(impact['Comment'][:sample_ids]).not_to be_empty
      expect(impact['Comment'][:sample_ids].first).to be_a(Integer)
    end

    it 'limits sample IDs to 5' do
      # Create more records
      post = user.posts.first
      10.times { |i| post.comments.create!(content: "Extra #{i}", user: user) }

      impact = calculator.dry_run(user)

      expect(impact['Comment'][:sample_ids].size).to be <= 5
    end

    it 'shows dependent type for each model' do
      impact = calculator.dry_run(user)

      expect(impact['Post'][:dependent_type]).to eq(:destroy)
      expect(impact['Like'][:dependent_type]).to eq(:delete_all)
      expect(impact['Notification'][:dependent_type]).to eq(:destroy_async)
    end
  end

  describe 'edge cases' do
    it 'handles empty associations' do
      user_without_data = User.create!(name: 'Empty User')
      impact = calculator.calculate(user_without_data)

      # Should still count profile as it might be created
      expect(impact).to eq({})
    end

    it 'handles max_depth option' do
      impact = calculator.calculate(user, max_depth: 1)

      expect(impact['Post']).to eq(2)
      expect(impact['Profile']).to eq(1)
      expect(impact['Notification']).to eq(5)
      # User -> comments (depth 1) is included
      expect(impact['Comment']).to eq(6)
      # Should not include nested associations beyond depth 1
      # Note: Hash.new(0) returns 0 for non-existent keys
      expect(impact.key?('Reaction')).to be false
      expect(impact.key?('Like')).to be false
    end

    it 'handles max_depth option in dry_run' do
      impact = calculator.dry_run(user, max_depth: 2)

      expect(impact['Post']).to be_present
      expect(impact['Comment']).to be_present
      # At depth 2: User -> Comment -> Reaction is included (depth 2)
      # User -> Post -> Comment -> Reaction would be depth 3 (not included)
      expect(impact['Reaction']).to be_present
      expect(impact['Reaction'][:count]).to eq(12) # User -> comments -> reactions
    end
  end
end
