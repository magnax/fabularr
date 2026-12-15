# frozen_string_literal: true

module Admin
  class Projects::IndexService < ApplicationService
    def initialize(admin, breadcrumbs)
      @admin = admin
      @breadcrumbs = breadcrumbs
    end

    def call
      {
        projects: projects,
        breadcrumbs: @breadcrumbs
      }
    end

    private

    def projects
      Admin::Project.all.map do |project|
        project.as_json(
          only: %i[id location_id elapsed duration],
          methods: %i[owner_id]
        ).merge({
                  location_name: project.location_name(character),
                  name: project.name(character, short: true),
                  owner_name: project.starting_character_name(character)
                }).with_indifferent_access
      end
    end

    def character
      @admin.characters.first
    end
  end
end
