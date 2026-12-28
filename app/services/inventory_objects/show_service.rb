# frozen_string_literal: true

module InventoryObjects
  class ShowService < ApplicationService
    def initialize(character, inventory_object_id)
      @character = character
      @inventory_object_id = inventory_object_id
    end

    def call
      {
        subject_id: inventory_object.subject_id,
        subject_type: 'Resource',
        amount: inventory_object.amount.to_i
      }
    end

    private

    def inventory_object
      @inventory_object ||= @character.inventory_objects.resource.find_by(
        id: @inventory_object_id
      )
    end
  end
end
