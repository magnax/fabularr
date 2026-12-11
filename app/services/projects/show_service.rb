# frozen_string_literal: true

module Projects
  class ShowService < ApplicationService
    def initialize(character, project_id)
      @character = character
      @project_id = project_id
    end

    def call
      {
        amount: amount,
        items_used: items_used,
        name: project_name,
        owner: owner?,
        participants: participants,
        problems: problems,
        project_id: project.id,
        progress: project.progress(1),
        repeats: repeats,
        resources_used: resources_used,
        run_type: run_type,
        start_day: start_day,
        starting_character_id: starting_character_id,
        starting_character_name: starting_character_name,
        time: time_needed,
        tools_needed: tools
      }
    end

    private

    def amount
      project.amount
    end

    def owner?
      project.starting_character == @character
    end

    def project_name
      project.name(@character, short: true)
    end

    def starting_character_id
      project.starting_character.id
    end

    def starting_character_name
      project.starting_character.name_for(@character)
    end

    def start_day
      TimeService.short_datetime(GameTime.last.datetime(project.created_at))
    end

    def participants
      project.workers.active.map do |worker|
        {
          id: worker.character_id,
          name: worker.character.name_for(@character),
          skill: character_skill(worker.character)
        }
      end
    end

    def character_skill(character)
      Skill::MAP_LEVELS[
        character.character_skills.find_by(skill_id: project.skill).level.to_i
      ]
    end

    def repeats
      return if repeat_description.blank?

      repeat_description.amount.to_i
    end

    def repeat_description
      @repeat_description ||= project.project_descriptions.repeat.first
    end

    def run_type
      @run_type ||= project.run_type || Project::MANUAL
    end

    def problems
      p = []

      p << I18n.t('views.projects.show.no_resources') unless all_resources?
      p << I18n.t('views.projects.show.no_items') unless all_items?

      p
    end

    def all_resources?
      resources_used.pluck(:to_add).all?(&:zero?)
    end

    def all_items?
      items_used.pluck(:to_add).all?(&:zero?)
    end

    def items_used
      item_descriptions.map do |description|
        {
          key: I18n.tn("items.#{description.subject.key}"),
          needed: description.amount_needed.to_i,
          to_add: (description.amount_needed - description.amount).to_i
        }
      end
    end

    def resources_used
      resource_descriptions.map do |description|
        {
          key: I18n.tn("resources.#{description.subject.key}"),
          needed: description.amount_needed.to_i,
          to_add: (description.amount_needed - description.amount).to_i
        }
      end
    end

    def resource_descriptions
      @resource_descriptions ||= project.project_descriptions.resource_in
    end

    def item_descriptions
      @item_descriptions ||= project.project_descriptions.item_in
    end

    def time_needed
      @time_needed ||= TimeService.display_time(project.duration)
    end

    def tools
      project.project_descriptions.tool.map do |desc|
        {
          key: desc.subject.key,
          present: desc.subject.key.in?(inventory_tools)
        }
      end
    end

    def inventory_tools
      @character.inventory_objects.item.map do |item|
        it = item.subject.item_type
        it.parent_item_type_id.present? ? it.parent_item_type.key : item.subject.key
      end.uniq
    end

    def project
      @project ||= Project.find_by(id: @project_id)
    end
  end
end
