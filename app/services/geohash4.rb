# frozen_string_literal: true

module Geohash4
  MIN_VAL = 0
  MAX_VAL = 10_000

  # length: how many hex numbers in resulting string
  # size: one dimension in pixels for square area
  def self.geohash(coords, length: 8, size: MAX_VAL)
    ar = encode(coords, res: length * 2, size:).split('')

    translate(ar)
  end

  def self.translate(value)
    value.each_slice(4).map do |slice|
      slice.join.to_i(2).to_s(16).upcase
    end.join
  end

  def self.interleave(val_x, val_y)
    val_x.split('').map.with_index { |v, i| "#{v}#{val_y[i]}" }.join
  end

  # res - resolution for one coordinate
  # result is 2 times longer, interleaved bits
  def self.encode(coords, res: 16, size: MAX_VAL)
    coords = coords.to_h.with_indifferent_access

    x = g_encode_value(coords[:x], res:, size:)
    y = g_encode_value(coords[:y], res:, size:)

    interleave(x, y)
  end

  # length:
  def self.g_encode_value(value, res: 16, size: MAX_VAL)
    map_vals(value, res:, size:).join('')
  end

  def self.map_vals(value, res: 16, size: MAX_VAL)
    vals = init_vals(size)

    (0..(res - 1)).map do
      if value < vals[1]
        vals[2] = vals[1]
        b = 0
      else
        vals[0] = vals[1]
        b = 1
      end
      vals[1] = (vals[2] + vals[0]) / 2

      b
    end
  end

  def self.init_vals(max_area = MAX_VAL)
    [MIN_VAL, (MIN_VAL + max_area) / 2, max_area].map(&:to_f)
  end

  def self.search_prefixes(coords, radius, res: 32, max_area: MAX_VAL)
    min_resolution = max_area.to_f / (2**res)
    factor = (radius / min_resolution).floor

    values = {
      x: g_encode_value(coords[:x], res: res - factor, size: max_area),
      y: g_encode_value(coords[:y], res: res - factor, size: max_area)
    }

    [
      [-1, -1], [0, -1], [1, -1],
      [-1, 0],  [0, 0],  [1, 0],
      [-1, 1],  [0, 1],  [1, 1]
    ].map do |dx, dy|
      translate(calculate_prefix(values, res - factor, dx, dy))
    end
  end

  def self.calculate_prefix(values_hash, res, d_x, d_y)
    px = ((values_hash[:x].to_i + d_x) + 32) % 32
    py = ((values_hash[:y].to_i + d_y) + 32) % 32

    interleave(slice(px, res), slice(py, res)).split('')
  end

  def self.slice(value, res)
    "#{'0' * res}#{value.to_s(2)}".slice(-res, res)
  end
end
