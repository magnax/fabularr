# frozen_string_literal: true

module Characters
  class InfoService < ApplicationService
    def initialize(character)
      @character = character
    end

    def call
      @character
        .as_json(only: %i[id location_id], methods: %i[age carrying_weight])
        .merge(
          {
            can_start_travel: @character.can_start_travel?,
            location: location_info,
            name: @character.name_for(@character)
          }
        ).with_indifferent_access
    end

    private

    def location_info
      return {} if location.blank?

      location
        .as_json
        .merge({
                 town: location.town?
               })
        .with_indifferent_access
    end

    def location
      @location ||= @character.location
    end
  end
end
