# frozen_string_literal: true

require 'test_helper'

class Geohash4Test < ActiveSupport::TestCase
  test '#g_encode_value, resolution 16 bits (default)' do
    res = Geohash4.g_encode_value(28, res: 16, size: 10_000)

    assert_equal 16, res.length
    assert_equal '0000000010110111', res

    res = Geohash4.g_encode_value(6732, res: 16, size: 10_000)

    assert_equal 16, res.length
    assert_equal '1010110001010110', res
  end

  test '#g_encode_value (minimal - 2 bits res., size 500 px)' do
    res = Geohash4.g_encode_value(14, res: 2, size: 500)

    assert_equal 2, res.length
    assert_equal '00', res

    res = Geohash4.g_encode_value(487, res: 2, size: 500)

    assert_equal 2, res.length
    assert_equal '11', res
  end

  test '#encode default resolution (16 bits)' do
    point = ActiveRecord::Point.new(x: 28, y: 6732)

    res = Geohash4.encode(point, res: 16, size: 10_000)
    assert_equal 32, res.length
    assert_equal '01000100010100001001101100111110', res
  end

  test '#encode (minimal 2 bit res. 500 px size)' do
    point = ActiveRecord::Point.new(x: 14, y: 487)

    res = Geohash4.encode(point, res: 2, size: 500)
    assert_equal 4, res.length
    assert_equal '0101', res
  end

  test '#geohash from point (coords), default length and size' do
    point = ActiveRecord::Point.new(x: 28, y: 6732)

    res = Geohash4.geohash(point, length: 8, size: 10_000)
    assert_equal 8, res.length
    assert_equal '44509B3E', res
  end

  test '#geohash from plain hash' do
    point = { x: 28, y: 6732 }

    res = Geohash4.geohash(point)
    assert_equal 8, res.length
    assert_equal '44509B3E', res
  end

  test '#geohash from hash with string keys' do
    point = { 'x' => 28, 'y' => 6732 }

    res = Geohash4.geohash(point)
    assert_equal 8, res.length
    assert_equal '44509B3E', res
  end

  test '#geohash with minimal 2 bit resolution and 500 px size' do
    res = Geohash4.geohash({ 'x' => 14, 'y' => 487 }, length: 1, size: 500)
    assert_equal 1, res.length
    assert_equal '5', res

    res = Geohash4.geohash({ 'x' => 450, 'y' => 487 }, length: 1, size: 500)
    assert_equal 1, res.length
    assert_equal 'F', res
  end

  test 'search prefixes for given radius (radius < resolution)' do
    # with 5 bits and 500x500 px area there are 32 (2^5) "cells"
    # each cell is 500 / 32 = 15.625 px wide.
    # so when we have radius of ie. 15 px we should consider the cell with given point
    # and 8 surrounding minimal cells
    radius = 15

    # point at upper left cell
    res = Geohash4.search_prefixes({ x: 14, y: 14 }, radius, res: 5, max_area: 500)

    assert_equal 9, res.length
    assert_equal %w[000 001 002 003 551 553 AA2 AA3 FF3], res.sort

    # point one cell right and down from upper left corner
    res = Geohash4.search_prefixes({ x: 24, y: 23 }, radius, res: 5, max_area: 500)

    assert_equal 9, res.length
    assert_equal %w[000 001 002 003 010 012 020 021 030], res.sort
  end

  test 'search prefixes for given radius (radius > minimal cell size)' do
    # with 5 bits and 500x500 px area there are 32 (2^5) "cells" (32 x 32)
    # each cell is 500 / 32 = 15.625 px wide.
    # when we now have radius of ie. 25 px it will be bigger than minimal cell
    # so we have to "zoom out" and consider bigger cell,
    # and its surrounding 8 (also bigger) cells
    radius = 25

    # point at upper left cell
    res = Geohash4.search_prefixes({ x: 14, y: 14 }, radius, res: 5, max_area: 500)

    assert_equal 9, res.length
    assert_equal %w[00 01 02 03 55 57 AA AB FF], res.sort

    # point one cell right and down from upper left corner
    res = Geohash4.search_prefixes({ x: 34, y: 33 }, radius, res: 5, max_area: 500)

    assert_equal 9, res.length
    assert_equal %w[00 01 02 03 04 06 08 09 0C], res.sort
  end
end
