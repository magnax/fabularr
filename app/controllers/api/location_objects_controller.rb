# frozen_string_literal: true

class Api::LocationObjectsController < ApplicationController
  before_action :current_character_set

  def show
    render json: {
      content: render_to_string(
        partial: 'api/location_objects/show',
        locals: LocationObjects::ShowTakeService.call(
          current_character, params[:id]
        )
      )
    }
  end
end
