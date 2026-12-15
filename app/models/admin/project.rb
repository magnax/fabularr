# frozen_string_literal: true

class Admin::Project < Project
  def location_name(admin)
    location.location_name(admin)&.name || location.name
  end

  def owner_id
    starting_character_id
  end

  def starting_character_name(admin)
    starting_character.name_for(admin)
  end
end
