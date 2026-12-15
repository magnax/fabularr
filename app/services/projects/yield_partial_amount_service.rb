# frozen_string_literal: true

module Projects
  class YieldPartialAmountService < ApplicationService
    def initialize(project, elapsed_time)
      @project = project
      @elapsed_time = elapsed_time
    end

    def call
      @project.update!(elapsed: new_elapsed_time)

      InventoryObjects::IncreaseAmountService.call(
        receiving_character,
        resource.key,
        resource_description.amount_needed * times_amount_added
      )

      update_description_or_finish_project!
    end

    private

    def times_amount_added
      times_repeated == repeat_amount ? times_repeated - 1 : times_repeated
    end

    def update_description_or_finish_project!
      if times_repeated == repeat_amount
        @project.update!(elapsed: @project.duration, checked_at: DateTime.current)

        Projects::FinishService.call(@project.id)
      else
        repeat_description.update!(amount: new_amount)

        repeat_description.destroy! if repeat_description.reload.amount == 1
      end
    end

    def new_amount
      repeat_amount - times_repeated
    end

    def new_elapsed_time
      @project.elapsed + @elapsed_time - (@project.duration * times_repeated)
    end

    def times_repeated
      @times_repeated ||= begin
        new_time = @project.elapsed + @elapsed_time

        t = new_time.to_i / @project.duration.to_i
        return repeat_amount if t > repeat_amount

        t
      end
    end

    def receiving_character
      @receiving_character ||= @project.starting_character
    end

    def resource
      @resource ||= resource_description.subject
    end

    def resource_description
      @resource_description ||= @project.project_descriptions.resource_out.first
    end

    def repeat_amount
      @repeat_amount ||= repeat_description.amount
    end

    def repeat_description
      @repeat_description ||= @project.project_descriptions.repeat.first
    end
  end
end
