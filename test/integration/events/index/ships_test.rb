# frozen_string_literal: true

require 'test_helper'

class EventsIndexShipsTest < ActionDispatch::IntegrationTest
  def setup
    @user = create(:user, email: 'user@me.com')
  end

  test 'names and links to ships' do
    fabular_city = create(:location, name: 'Fabular City')
    sloop = create(:location, :ship, parent_location: fabular_city, name: 'My Ship')

    create(:character, name: 'Magnus', location: fabular_city, user: @user)

    sign_in
    click_link 'Magnus'

    assert_equal 200, page.status_code

    assert_content 'My Ship (sloop)'
    assert_link nil, title: 'Enter this ship',
                     href: "#{host}/en/locations/#{sloop.id}/enter"
  end

  test 'show "undock" option when character in ship' do
    fabular_city = create(:location)
    sloop = create(:location, :ship, parent_location: fabular_city, name: 'My Ship')

    character = create(:character, name: 'Magnus', location: sloop, user: @user)
    create(:location_name, location: fabular_city, character: character,
                           name: 'Fabular City')

    sign_in
    click_link 'Magnus'

    assert_equal 200, page.status_code

    assert_content 'Fabular City (My Ship) - [sloop]'
    assert_link 'Undock', href: "#{host}/en/locations/#{sloop.id}/undock"
  end

  test 'show direction and speed when ship is moving' do
    sloop = create(:ship, name: 'My Ship')
    create(:character, name: 'Magnus', location: sloop, user: @user)
    create(:traveller, subject: sloop, direction: 200, speed: 80)

    sign_in
    click_link 'Magnus'

    assert_equal 200, page.status_code

    assert_content 'My Ship - [sloop]'
    assert_content 'This ship is currently sailing in the direction 200 with 80 percent speed'
  end

  test 'do not show exits when ship is moving' do
    sloop = create(:ship, name: 'My Ship')
    create(:character, name: 'Magnus', location: sloop, user: @user)
    create(:traveller, subject: sloop, direction: 200, speed: 80)

    sign_in
    click_link 'Magnus'

    assert_equal 200, page.status_code

    assert_content 'My Ship - [sloop]'
    assert_selector 'div[class="title-bar"]', text: 'Map'
    assert_no_content 'Exits (roads)'
  end

  test 'show lighthouses with proper proximity' do
    sloop = create(:ship, name: 'My Ship', coords: { x: 100, y: 100 })
    create(:character, name: 'Magnus', location: sloop, user: @user)
    create(:traveller, subject: sloop, direction: 200, speed: 80)

    # TODO: for now lighthouses don't have light inside, so they are visible
    # from 60 px distance, with the name visible
    # With light added it will change, so lighthouses with light turned on
    # will be visible (without name) from 200 px distance
    create(:location, :lighthouse, name: 'Visible Lighthouse',
                                   coords: { x: 150, y: 100 })
    create(:location, :lighthouse, name: 'Invisible Lighthouse',
                                   coords: { x: 150, y: 150 })

    sign_in
    click_link 'Magnus'

    assert_equal 200, page.status_code

    assert_content 'My Ship - [sloop]'
    assert_selector 'div[class="title-bar"]', text: 'Visible nearby'
    assert_content 'Visible Lighthouse (lighthouse) - fairly close-by in direction 90'
    assert_content 'lighthouse - far away in direction 135'
  end
end
