# frozen_string_literal: true

class Admin::RecipesController < Admin::ApplicationController
  def index
    render locals: Admin::Recipes::IndexService.call(breadcrumbs)
  end

  def reseed
    Seeds::Recipes.call

    redirect_to admin_recipes_url
  end

  private

  def breadcrumbs
    default_breadcrumbs << :separator << 'Recipes'
  end
end
