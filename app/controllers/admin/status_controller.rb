# frozen_string_literal: true

class Admin::StatusController < Admin::ApplicationController
  def index
    render locals: { status: Admin::Statuses::ShowService.call, breadcrumbs: breadcrumbs }
  end

  private

  def breadcrumbs
    default_breadcrumbs << :separator << 'Status'
  end
end
