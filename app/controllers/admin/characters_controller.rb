# frozen_string_literal: true

class Admin::CharactersController < Admin::ApplicationController
  def index
    render locals: Admin::Characters::IndexService.call(current_user, breadcrumbs)
  end

  private

  def breadcrumbs
    default_breadcrumbs << :separator << 'Characters'
  end
end
