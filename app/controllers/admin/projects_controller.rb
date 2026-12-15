# frozen_string_literal: true

class Admin::ProjectsController < Admin::ApplicationController
  def index
    # TODO: limit + pagination!
    render locals: Admin::Projects::IndexService.call(current_user, breadcrumbs)
  end

  private

  def breadcrumbs
    default_breadcrumbs << :separator << 'Projects'
  end
end
