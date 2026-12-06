require "csv"

class IcoreImporter
  class FormatError < StandardError; end

  POSITIONS = { external_id: 0, title: 1, acronym: 2, source: 3, rank: 4 }.freeze
  SOURCE_PATTERN = /\A(?:I?CORE|ERA)\d{4}\z/

  COLUMN_ALIASES = {
    title: %w[title name],
    acronym: %w[acronym],
    rank: %w[rank],
    source: %w[source],
    external_id: %w[id],
    dblp_url: %w[dblp dblp_url]
  }.freeze
  REQUIRED_COLUMNS = %i[title rank].freeze

  def initialize(path, source: IcoreEntry::CURRENT_SOURCE)
    @path = path
    @source = source
  end

  def call
    rows = CSV.read(@path, encoding: "bom|utf-8", liberal_parsing: true)
    count = 0

    extract_records(rows).each do |record|
      attributes = build_attributes(record)
      next if attributes.nil?

      entry = IcoreEntry.find_or_initialize_by(source: attributes.delete(:source), title: attributes.delete(:title))
      entry.update!(attributes)
      count += 1
    end

    Conference.find_each(&:rematch_icore!)
    count
  end

  private

  def extract_records(rows)
    first, *rest = rows
    return [] if first.nil?

    if headerless?(first)
      rows.map { |row| POSITIONS.transform_values { |index| clean(row[index]) } }
    else
      columns = detect_columns(first)
      rest.map { |row| columns.transform_values { |index| clean(row[index]) } }
    end
  end

  def headerless?(row)
    row[3].to_s.strip.match?(SOURCE_PATTERN)
  end

  def detect_columns(headers)
    by_name = {}
    headers.each_with_index { |header, index| by_name[header.to_s.strip.downcase] ||= index }

    found = COLUMN_ALIASES.filter_map do |key, names|
      index = names.filter_map { |name| by_name[name] }.first
      [ key, index ] if index
    end.to_h

    missing = REQUIRED_COLUMNS - found.keys
    return found if missing.empty?

    raise FormatError, "В файле нет колонок: #{missing.join(', ')}. Найдены: #{headers.compact.join(', ')}"
  end

  def build_attributes(record)
    return if record[:title].blank? || record[:rank].blank?

    source = record[:source] || @source
    return if source != @source

    { source: source, title: record[:title], rank: record[:rank], acronym: record[:acronym],
      external_id: record[:external_id]&.to_i, dblp_url: record[:dblp_url] }
  end

  def clean(value)
    value.to_s.strip.presence
  end
end
