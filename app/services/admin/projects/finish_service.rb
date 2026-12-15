# frozen_string_literal: true

module Admin
  class Projects::FinishService < ApplicationService
    def initialize(project_id)
      @project_id = project_id
    end

    def call
      return if project.blank?

      project.update!(
        elapsed: project.duration - 1,
        checked_at: DateTime.current - 5.minutes
      )

      project.workers.create!(character: project.starting_character) if no_workers?

      ::Projects::ProgressService.call(project.id)
    end

    private

    def no_workers?
      project.workers.active.empty?
    end

    def project
      @project ||= Project.find_by(id: @project_id)
    end
  end
end
