# frozen_string_literal: true

class Admin::ProjectsController < Admin::ApplicationController
  def index
    # TODO: limit + pagination!
    render locals: Admin::Projects::IndexService.call(current_user, breadcrumbs)
  end

  def finish
    Admin::Projects::FinishService.call(params[:project_id])

    redirect_to :admin_projects
  end

  private

  def breadcrumbs
    default_breadcrumbs << :separator << 'Projects'
  end
end
