# frozen_string_literal: true

require 'test_helper'
class ProjectsCreateLocationFinishServiceTest < ActiveSupport::TestCase
  def setup
    create(:resource, :raw_resource)
  end

  def call_service(project_id)
    Projects::FinishService.call(project_id)
  end

  def set_map_expectations!(pos_x, pos_y, location_type)
    Maps.expects(:location_type).with(pos_x, pos_y).returns(location_type)
    Maps.expects(:seashore?).with(pos_x, pos_y).returns(false)
    Maps.expects(:lakeshore?).with(pos_x, pos_y).returns(false)
  end

  test '#create_location creates new location' do
    location_type = create(:location_type, key: 'tundra')
    set_map_expectations!(300, 200, location_type)
    starting_character = create(:character, location: nil,
                                            coords: { x: 300, y: 200 })
    ghash = Geohash4.geohash(starting_character.coords)
    create(:traveller, subject: starting_character, speed: 0)
    project = create(:project, :create_location,
                     location: nil, starting_character: starting_character)
    create(:project_description, description_type: ProjectDescription::LOCATION,
                                 project: project,
                                 metadata: { coords: { x: 300, y: 200 } })
    worker = create(:worker, project: project, character: starting_character)
    assert_nil worker.left_at

    assert_difference -> { Location.count } => 1,
                      -> { Traveller.count } => -1,
                      -> { Event.count } => 1,
                      -> { ProjectDescription.count } => 0 do
      call_service(project.id)
    end

    location = Location.last
    assert_equal 'town', location.location_class.key
    assert_equal 'tundra', location.location_type.key
    assert_equal [300, 200], location.coords.to_a
    assert_equal ghash, location.ghash
    assert_equal location.id, starting_character.reload.location_id
    assert_not starting_character.travelling?

    assert_not_nil worker.reload.left_at
    assert_equal location.id, project.project_descriptions.sole.subject_id

    event = Event.where(receiver_character_id: starting_character.id).last
    assert_equal "New location (#{location.location_type.key}) is successfully created", event.body
  end

  test '#create_location - add nearby travelling characters to new location' do
    location_type = create(:location_type, key: 'tundra')
    set_map_expectations!(300, 200, location_type)
    starting_character = create(:character, location: nil,
                                            coords: { x: 300, y: 200 })
    travelling_character = create(:character, location: nil,
                                              coords: { x: 302, y: 199 })
    # far away traveller:
    create(:character, location: nil, coords: { x: 312, y: 199 })
    create(:traveller, subject: starting_character, speed: 0)
    create(:traveller, subject: travelling_character, speed: 10)
    project = create(:project, :create_location,
                     location: nil, starting_character: starting_character)
    create(:project_description, description_type: ProjectDescription::LOCATION,
                                 project: project,
                                 metadata: { coords: { x: 300, y: 200 } })
    worker = create(:worker, project: project, character: starting_character)
    assert_nil worker.left_at

    assert_difference -> { Traveller.count } => -2,
                      -> { Event.count } => 2 do
      call_service(project.id)
    end

    location = Location.last
    assert_equal 'town', location.location_class.key
    assert_equal 'tundra', location.location_type.key
    assert_equal [300, 200], location.coords.to_a
    assert_equal location.id, starting_character.reload.location_id
    assert_not starting_character.travelling?

    assert_equal location.id, travelling_character.reload.location_id
    assert_not travelling_character.travelling?

    assert_not_nil worker.reload.left_at
    assert_equal location.id, project.project_descriptions.sole.subject_id

    event = Event.where(receiver_character_id: starting_character.id).last
    assert_equal "New location (#{location.location_type.key}) is successfully created", event.body

    event = Event.where(receiver_character_id: travelling_character.id).last
    assert_equal 'You arrived at newly created town', event.body
  end

  test 'starting character is not present when project finishes' do
    location_type = create(:location_type, key: 'tundra')
    set_map_expectations!(300, 200, location_type)
    starting_character = create(:character, location: nil,
                                            coords: { x: 300, y: 200 })
    other_character = create(:character, location: nil,
                                         coords: { x: 300, y: 200 })
    create(:traveller, subject: starting_character, speed: 0)
    create(:traveller, subject: other_character, speed: 0)
    project = create(:project, :create_location,
                     location: nil, starting_character: starting_character)
    create(:project_description, description_type: ProjectDescription::LOCATION,
                                 project: project, metadata: {
                                   coords: { x: 300, y: 200 }
                                 })
    worker = create(:worker, project: project, character: other_character)
    starting_character.update!(coords: { x: 350, y: 250 })

    assert_nil worker.left_at

    assert_difference -> { Location.count } => 1,
                      -> { Traveller.count } => -1,
                      -> { Event.count } => 1,
                      -> { ProjectDescription.count } => 0 do
      call_service(project.id)
    end

    location = Location.last
    assert_equal 'town', location.location_class.key
    assert_equal 'tundra', location.location_type.key
    assert_equal [300, 200], location.coords.to_a
    assert_equal location.id, other_character.reload.location_id
    assert_not other_character.travelling?

    assert_not_nil worker.reload.left_at
    assert_equal location.id, project.project_descriptions.sole.subject_id

    assert_equal 0, Event.where(receiver_character_id: starting_character.id).count
  end
end
