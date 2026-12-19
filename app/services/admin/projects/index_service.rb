# frozen_string_literal: true

module Admin
  class Projects::IndexService < ApplicationService
    def initialize(admin, breadcrumbs, params = {})
      @admin = admin
      @breadcrumbs = breadcrumbs
      @params = params
    end

    def call
      {
        projects: projects,
        breadcrumbs: @breadcrumbs
      }
    end

    private

    def projects
      all_projects.map do |project|
        project.as_json(
          only: %i[id duration elapsed location_id ready],
          methods: %i[owner_id]
        ).merge({
                  active_workers_count: project.workers.active.length,
                  location_name: project.location_name(character),
                  name: project.name(character, short: true),
                  owner_name: project.starting_character_name(character),
                  pending: project.pending?
                }).with_indifferent_access
      end
    end

    def all_projects
      q = Admin::Project
      q = if all?
            q.all
          else
            q.where('elapsed < duration')
          end

      q.order(:id)
    end

    def all?
      %w[a all].include?(@params['show']&.downcase)
    end

    def character
      @character ||= @admin.characters.first
    end
  end
end
