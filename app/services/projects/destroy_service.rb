# frozen_string_literal: true

module Projects
  class DestroyService < ApplicationService
    def initialize(character, project_id)
      @character = character
      @project_id = project_id
    end

    def call
      raise Projects::NotOwnerError unless owner?

      release_resources!

      project.destroy!
    end

    private

    def owner?
      @character == project.starting_character
    end

    def release_resources!
      if project.elapsed.zero?
        project.project_descriptions.resource_in.each do |description|
          yield_resource(description)
        end
      else
        release_materials_and_products!
      end
    end

    def release_materials_and_products!
      fraction = project.elapsed / project.duration.to_f

      project.project_descriptions.resource_in.each do |description|
        yield_resource(description, fraction)
      end

      project.project_descriptions.resource_out.each do |description|
        yield_resource(description, fraction)
      end
    end

    def yield_resource(description, fraction = 1)
      return if description.amount.zero?

      InventoryObjects::IncreaseAmountService.call(
        @character, description.subject.key, (description.amount * fraction).round.to_i
      )
    end

    def project
      @project ||= Project.find_by(id: @project_id)
    end
  end
end
