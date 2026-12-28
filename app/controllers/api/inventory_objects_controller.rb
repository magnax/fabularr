# frozen_string_literal: true

class Api::InventoryObjectsController < ApplicationController
  before_action :current_character_set

  def show
    render json: {
      content: render_to_string(
        partial: 'api/inventory_objects/show',
        locals: InventoryObjects::ShowService.call(
          current_character, params[:id]
        )
      )
    }
  end
end
