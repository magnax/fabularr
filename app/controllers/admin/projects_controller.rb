# frozen_string_literal: true

class Admin::ProjectsController < Admin::ApplicationController
  def index
    # TODO: limit + pagination!
    render locals: Admin::Projects::IndexService.call(
      current_user, breadcrumbs, projects_params
    )
  end

  def advance
    Admin::Projects::AdvanceService.call(params[:project_id])

    redirect_to :admin_projects
  end

  def finish
    Admin::Projects::FinishService.call(params[:project_id])

    redirect_to :admin_projects
  end

  private

  def projects_params
    params.permit(:show)
  end

  def breadcrumbs
    default_breadcrumbs << :separator << 'Projects'
  end
end
