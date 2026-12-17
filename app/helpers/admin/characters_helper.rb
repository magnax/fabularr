# frozen_string_literal: true

module Admin::CharactersHelper
  def coords(obj)
    obj[:coords].present? ? "(#{obj[:coords][:x].round(2)}, #{obj[:coords][:y].round(2)})" : '-'
  end
end
