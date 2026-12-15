# frozen_string_literal: true

require 'test_helper'

class ProjectsCollectProgressServiceTest < ActiveSupport::TestCase
  def setup
    @project_check_time = DateTime.parse('2026-02-01 11:00:00')
  end

  def call_service(project_id)
    Projects::ProgressService.call(project_id)
  end

  test 'collect - worker with speed > 1' do
    time = DateTime.parse('2026-02-01 11:00:00')
    Timecop.freeze(time)
    project = create(:project, :collect,
                     duration: 1000, elapsed: 0,
                     checked_at: nil)
    create(:worker, project: project,
                    character: create(:character),
                    left_at: nil, speed: 1.5)

    Timecop.freeze(time + 10.minutes) do
      assert_difference -> { project.reload.elapsed }, 900 do
        call_service(project.id)
      end
    end

    project.reload

    assert_equal time + 10.minutes, project.checked_at
    Timecop.unfreeze
  end

  test 'collect - project nearly finished' do
    time = DateTime.parse('2026-02-01 11:00:00')
    Timecop.freeze(time)
    location = create(:location)
    stone = create(:resource, key: 'stone')
    project = create(:project, :collect,
                     location: location,
                     duration: 1000, elapsed: 999,
                     checked_at: time - 5.minutes)
    create(:location_resource, resource: stone,
                               location: location, status: true)
    create(:worker, project: project,
                    character: create(:character),
                    left_at: nil)
    create(:project_description, :resource_out,
           project: project, subject: stone, amount_needed: 2)

    assert location.location_resources.visible.any?

    Timecop.freeze(time + 5.minutes) do
      assert_difference -> { LocationObject.count } => 1 do
        call_service(project.id)
      end
    end

    project.reload

    assert_equal time + 5.minutes, project.checked_at
    assert_equal project.elapsed, project.duration
    Timecop.unfreeze
  end

  test 'collect - repeating project, first repeat' do
    time = DateTime.parse('2026-02-01 11:00:00')
    Timecop.freeze(time)
    stone = create(:resource, key: 'stone')
    project = create(:project, :collect,
                     duration: 600, elapsed: 0,
                     checked_at: nil)
    create(:project_description, :repeat, project: project, amount: 2)
    create(:project_description, :resource_out,
           project: project, subject: stone, amount_needed: 2)
    create(:worker, project: project,
                    character: create(:character),
                    left_at: nil)
    create(:location_resource, resource: stone,
                               location: project.starting_character.location, status: true)

    Timecop.freeze(time + 11.minutes) do
      assert_difference -> { InventoryObject.count } => 1,
                        -> { ProjectDescription.count } => -1 do
        call_service(project.id)
      end
    end

    Timecop.unfreeze
  end

  test 'collect - repeating project, first repeat 2' do
    time = DateTime.parse('2026-02-01 11:00:00')
    Timecop.freeze(time)

    location = create(:location)
    stone = create(:resource, key: 'stone')
    create(:location_resource, resource: stone,
                               location: location, status: true)
    project = create(:project, :collect,
                     location: location,
                     duration: 600, elapsed: 599,
                     checked_at: time)
    repeat_description = create(:project_description, :repeat, project: project, amount: 5)
    create(:project_description, :resource_out,
           project: project, subject: stone, amount_needed: 200)
    create(:worker, project: project,
                    character: create(:character),
                    left_at: nil)

    Timecop.freeze(time + 5.minutes) do
      assert_difference -> { InventoryObject.count } => 1,
                        -> { ProjectDescription.count } => 0 do
        call_service(project.id)
      end

      assert_equal 299, project.reload.elapsed
      assert_equal 4, repeat_description.reload.amount
    end

    Timecop.unfreeze
  end
end
