# frozen_string_literal: true

# rubocop:disable Metrics/ModuleLength

module Definitions::Recipes
  RECIPES = [
    {
      key: 'copper#collect',
      skill: 'digging',
      instructions: [
        { key: 'tool#pickaxe', speed: 2 },
        { key: 'tool#bronze_pickaxe', speed: 2 }
      ]
    },
    {
      key: 'drop_spindle#machinery',
      base_speed: '1d',
      portable: true,
      skill: 'manufacturing_machines',
      instructions: [
        { key: 'resource#stone', amount: 50 },
        {
          key: 'item#small_shaft', amount: 1,
          options: [
            { key: 'small_wooden_shaft' },
            { key: 'small_bone_shaft' }
          ]
        }
      ]
    },
    {
      key: 'lasso#item',
      base_speed: '2d',
      skill: 'manufacturing_tools',
      instructions: [
        { key: 'resource#string', amount: 500 }
      ]
    },
    {
      key: 'small_bone_shaft#item',
      base_speed: '1d',
      skill: 'carpenting',
      instructions: [
        { key: 'resource#small_bones', amount: 50 },
        { key: 'tool#knife',
          options: [
            { key: 'steel_knife' },
            { key: 'bone_knife' }
          ] }
      ]
    },
    {
      key: 'small_firewood_shaft#item',
      base_speed: '1d',
      skill: 'carpenting',
      instructions: [
        { key: 'resource#firewood', amount: 50 },
        { key: 'tool#knife' }
      ]
    },
    {
      key: 'small_wooden_shaft#item',
      base_speed: '1d',
      skill: 'carpenting',
      instructions: [
        { key: 'resource#wood', amount: 50 },
        { key: 'tool#knife' }
      ]
    },
    {
      key: 'small_fire_pit#machinery',
      # TODO: base_speed is building/collecting time, can be confused with travel speed
      base_speed: 3000,
      placement: 'outside_all',
      skill: 'manufacturing_machines',
      instructions: [
        { key: 'resource#stone', amount: 500 }
      ]
    },
    {
      key: 'small_wooden_cart#vehicle',
      base_speed: 3000,
      skill: 'manufacturing_vehicles',
      instructions: [
        { key: 'resource#wood', amount: 500 }
      ]
    },
    {
      key: 'sloop#ship',
      base_speed: 3000,
      skill: 'shipbuilding',
      instructions: [
        { key: 'resource#iron', amount: 200 },
        { key: 'resource#wood', amount: 14_000 },
        { key: 'tool#hammer',
          options: [
            { key: 'stone_hammer' },
            { key: 'steel_hammer' }
          ] }
      ]
    },
    {
      key: 'stone_cleaver#item',
      base_speed: 3600,
      skill: 'manufacturing_tools',
      instructions: [
        { key: 'resource#stone', amount: 300 }
      ]
    },
    {
      key: 'stone_hammer#item',
      base_speed: 3600,
      skill: 'manufacturing_tools',
      instructions: [
        { key: 'resource#stone', amount: 100 },
        { key: 'item#stone_cleaver', amount: 1 },
        { key: 'item#small_shaft', amount: 1,
          options: [
            { key: 'small_wooden_shaft' },
            { key: 'small_bone_shaft' }
          ] }
      ]
    },
    {
      key: 'stone_knife#item',
      base_speed: 3600,
      skill: 'manufacturing_tools',
      instructions: [
        { key: 'resource#stone', amount: 100 }
      ]
    },
    {
      key: 'wood#collect',
      skill: 'foresting',
      instructions: [
        { key: 'tool#stone_knife', speed: 1.2 },
        { key: 'tool#stone_axe', speed: 2 }
      ]
    }
  ].freeze
end

# rubocop:enable Metrics/ModuleLength
