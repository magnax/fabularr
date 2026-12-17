# frozen_string_literal: true

module Admin
  class Characters::IndexService < ApplicationService
    def initialize(admin, breadcrumbs)
      @admin = admin
      @breadcrumbs = breadcrumbs
    end

    def call
      {
        characters: characters,
        breadcrumbs: @breadcrumbs
      }
    end

    private

    def characters
      Character.all.map do |character|
        character.as_json(only: %i[id coords damage gender hunger location_id user_id])
                 .merge(
                   {
                     location_name: location_name(character),
                     travel: character.travelling? ? 'T' : nil,
                     coords: coords(character)
                   }
                 ).with_indifferent_access
      end
    end

    def location_name(character)
      character.location.location_name(admin_char)&.name || character.location.name
    end

    def coords(character)
      return {} unless character.travelling?

      {
        x: character.traveller.subject.coords&.x,
        y: character.traveller.subject.coords&.y
      }.with_indifferent_access
    end

    def admin_char
      @admin_char ||= @admin.characters.first
    end
  end
end
