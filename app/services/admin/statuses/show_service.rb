# frozen_string_literal: true

module Admin
  class Statuses::ShowService < ApplicationService
    def call
      {
        project_progress: {
          enabled: enabled?('projects'),
          working: description_for('ProjectsProgressJob')
        },
        travel_progress: {
          enabled: enabled?('travels'),
          working: description_for('TravellersUpdateJob')
        },
        feed_job: {
          enabled: 'enabled',
          working: description_for('FeedJob')
        }
      }
    end

    private

    def enabled?(key)
      setting(key) ? 'enabled' : 'disabled'
    end

    def description_for(key)
      job_active = nil

      # active?
      s = Sidekiq::Queue.new
      job_active = s.map { |j| j['class'] == key } if s.size

      # scheduled?
      s = Sidekiq::ScheduledSet.new
      job_scheduled = s.scan('*').filter { |j| j.display_class == key }

      job_active.any? || job_scheduled.any? ? 'working' : 'not_working'
    end

    def setting(key)
      Setting.where(key: key).first&.value
    end
  end
end
