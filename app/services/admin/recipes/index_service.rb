# frozen_string_literal: true

module Admin
  class Recipes::IndexService < ApplicationService
    def initialize(breadcrumbs)
      @breadcrumbs = breadcrumbs
    end

    def call
      {
        recipes: recipes,
        breadcrumbs: @breadcrumbs
      }
    end

    private

    def recipes
      Recipe.order(:id).includes(:skill, :recipe_instructions).map do |recipe|
        recipe
          .as_json(only: %i[id base_speed key recipe_type run_type])
          .merge(
            {
              instructions_count: recipe.recipe_instructions.length,
              skill: recipe.skill.key
            }
          )
          .with_indifferent_access
      end
    end
  end
end
