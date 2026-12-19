# frozen_string_literal: true

module Admin
  class Projects::AdvanceService < ApplicationService
    def initialize(project_id)
      @project_id = project_id
    end

    def call
      elapsed = (project.duration * 0.99).to_i
      elapsed = project.duration - 1 if elapsed == project.duration
      project.update!(elapsed: elapsed)
    end

    private

    def project
      @project ||= Project.find_by(id: @project_id)
    end
  end
end
