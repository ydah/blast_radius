# frozen_string_literal: true

require 'spec_helper'
require_relative '../support/active_record'

RSpec.describe BlastRadius::Analyzer do
  let(:analyzer) { described_class.new }

  describe '#analyze' do
    context 'with User model' do
      let(:associations) { analyzer.analyze(User) }

      it 'returns array of associations with dependent options' do
        expect(associations).to be_an(Array)
        expect(associations).not_to be_empty
      end

      it 'includes posts association with destroy dependent' do
        posts_assoc = associations.find { |a| a[:name] == :posts }
        expect(posts_assoc).not_to be_nil
        expect(posts_assoc[:type]).to eq(:has_many)
        expect(posts_assoc[:dependent]).to eq(:destroy)
        expect(posts_assoc[:class_name]).to eq('Post')
      end

      it 'includes profile association with destroy dependent' do
        profile_assoc = associations.find { |a| a[:name] == :profile }
        expect(profile_assoc).not_to be_nil
        expect(profile_assoc[:type]).to eq(:has_one)
        expect(profile_assoc[:dependent]).to eq(:destroy)
      end

      it 'includes notifications association with destroy_async dependent' do
        notifications_assoc = associations.find { |a| a[:name] == :notifications }
        expect(notifications_assoc).not_to be_nil
        expect(notifications_assoc[:dependent]).to eq(:destroy_async)
      end

      it 'includes all expected associations' do
        association_names = associations.map { |a| a[:name] }
        expect(association_names).to contain_exactly(:posts, :comments, :profile, :notifications)
      end
    end

    context 'with Post model' do
      let(:associations) { analyzer.analyze(Post) }

      it 'includes comments association with destroy dependent' do
        comments_assoc = associations.find { |a| a[:name] == :comments }
        expect(comments_assoc).not_to be_nil
        expect(comments_assoc[:dependent]).to eq(:destroy)
      end

      it 'includes likes association with delete_all dependent' do
        likes_assoc = associations.find { |a| a[:name] == :likes }
        expect(likes_assoc).not_to be_nil
        expect(likes_assoc[:dependent]).to eq(:delete_all)
      end
    end

    context 'with Comment model' do
      let(:associations) { analyzer.analyze(Comment) }

      it 'includes reactions association with destroy dependent' do
        reactions_assoc = associations.find { |a| a[:name] == :reactions }
        expect(reactions_assoc).not_to be_nil
        expect(reactions_assoc[:dependent]).to eq(:destroy)
      end
    end

    context 'with invalid input' do
      it 'returns empty array for non-ActiveRecord class' do
        expect(analyzer.analyze(String)).to eq([])
      end

      it 'returns empty array for nil' do
        expect(analyzer.analyze(nil)).to eq([])
      end
    end
  end
end
