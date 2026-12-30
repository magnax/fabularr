# frozen_string_literal: true

require 'test_helper'

class ProjectsShowTest < ActionDispatch::IntegrationTest
  def setup
    @user = create(:user)
    @location = create(:location)
    @character = create(:character, name: 'Magnus', user: @user, location: @location, spawn_location: @location)
    sign_in(@user)
    click_link 'Magnus'
  end

  def path(project_id)
    "/en/projects/#{project_id}"
  end

  test 'show remove link if owner' do
    project = create(:project, starting_character: @character)

    visit(path(project.id))

    assert_equal 200, page.status_code
    assert_link 'Remove project'
  end

  test 'cannot remove project if not owner' do
    project = create(:project, starting_character: create(:character))

    visit(path(project.id))

    assert_equal 200, page.status_code
    assert_no_link 'Remove project'
  end
end
