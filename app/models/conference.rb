class Conference < ApplicationRecord
  MAX_FILTER_VALUES = 10
  CATALOG_ANY = "any".freeze
  INDEXING_COLUMNS = { "scopus" => "is_scopus", "elibrary" => "is_elibrary" }.freeze

  after_create_commit  :broadcast_to_catalog
  after_destroy_commit :broadcast_removal_from_catalog
  belongs_to :creator, class_name: "User", optional: true, inverse_of: :created_conferences
  belongs_to :icore_entry, optional: true
  has_many :bookmarks, dependent: :destroy
  has_many :bookmarked_by_users, through: :bookmarks, source: :user

  enum :status, { draft: 0, published: 1 }, default: :published

  validates :title, :description, :location, :start_date, :end_date, :submission_deadline, presence: true
  validates :title, length: { maximum: 200 }
  validates :website_url, presence: true,
            format: { with: /\Ahttps?:\/\/\S+\z/i, message: "должна начинаться с http:// или https://" }
  validates :acronym, length: { maximum: 30 }
  validate :end_date_after_start_date
  validate :submission_deadline_before_start_date

  before_save :match_icore, if: :icore_match_needed?

  scope :upcoming, -> { where("submission_deadline >= ?", Date.current).order(start_date: :asc) }
  scope :in_location, ->(locations) {
    cities = Conference.normalize_locations(locations)
    cities.empty? ? all : where(location: cities)
  }
  scope :indexed_in, ->(kinds, match = "any") {
    selected = Conference.normalize_indexing(kinds)
    next all if selected.empty?

    columns = selected.map { |kind| INDEXING_COLUMNS.fetch(kind) }
    if match.to_s == "all"
      where(columns.index_with(true))
    else
      where(columns.map { |column| Conference.arel_table[column].eq(true) }.reduce(:or))
    end
  }

  def rematch_icore!
    entry = IcoreEntry.find_match(title: title, acronym: acronym)
    update_columns(icore_entry_id: entry&.id, icore_checked_at: Time.current)
  end

  def icore_match_needed?
    new_record? || title_changed? || acronym_changed? || icore_checked_at.nil?
  end

  def self.normalize_indexing(kinds)
    Array(kinds).map(&:to_s) & INDEXING_COLUMNS.keys
  end

  def self.normalize_locations(locations)
    Array(locations).map(&:to_s).reject(&:blank?).uniq.first(MAX_FILTER_VALUES)
  end

  def self.indexing_key(kinds, match = nil)
    selected = normalize_indexing(kinds).sort
    return CATALOG_ANY if selected.empty?

    key = selected.join("_")
    selected.size > 1 && match.to_s == "all" ? "#{key}_all" : key
  end

  def self.location_key(location)
    location.present? ? Digest::SHA1.hexdigest(location.to_s)[0, 16] : CATALOG_ANY
  end

  def self.catalog_stream(indexing: nil, match: nil, location: nil)
    [ "catalog", indexing_key(indexing, match), location_key(location) ]
  end

  def self.catalog_streams_for(indexing: nil, match: nil, location: nil)
    indexing_part = indexing_key(indexing, match)
    cities = normalize_locations(location)
    location_keys = cities.empty? ? [ CATALOG_ANY ] : cities.map { |city| location_key(city) }
    location_keys.uniq.map { |key| [ "catalog", indexing_part, key ] }
  end

  def indexing_keys
    mine = INDEXING_COLUMNS.select { |_kind, column| self[column] }.keys
    kinds = INDEXING_COLUMNS.keys.sort
    keys = [ CATALOG_ANY ]

    (1..kinds.size).each do |size|
      kinds.combination(size).each do |subset|
        keys << Conference.indexing_key(subset, "any") if (subset & mine).any?
        keys << Conference.indexing_key(subset, "all") if subset.size > 1 && (subset - mine).empty?
      end
    end
    keys.uniq
  end

  def listed_in_catalog?
    published? && submission_deadline >= Date.current
  end

  def catalog_streams
    indexing_keys.product([ nil, location ]).map do |indexing_key, loc|
      [ "catalog", indexing_key, Conference.location_key(loc) ]
    end.uniq
  end

  def self.filtered(params)
    published.upcoming
             .indexed_in(params[:indexing], params[:match])
             .in_location(params[:location])
  end

  def registration_open?
    submission_deadline >= Date.current
  end

  def days_until_deadline
    return 0 if submission_deadline < Date.current
    (submission_deadline - Date.current).to_i
  end

  def indexing_badge
    if is_scopus && is_elibrary then "Scopus & eLibrary"
    elsif is_scopus then "Scopus"
    elsif is_elibrary then "eLibrary"
    else "Без индексации"
    end
  end

  def owned_by?(user)
    user.present? && creator_id.present? && creator_id == user.id
  end

  private

  def match_icore
    self.icore_entry = IcoreEntry.find_match(title: title, acronym: acronym)
    self.icore_checked_at = Time.current
  end

  def end_date_after_start_date
    return if end_date.blank? || start_date.blank?
    errors.add(:end_date, "должна быть не раньше даты начала") if end_date < start_date
  end

  def submission_deadline_before_start_date
    return if submission_deadline.blank? || start_date.blank?
    errors.add(:submission_deadline, "должен быть не позже даты начала") if submission_deadline > start_date
  end

  def broadcast_to_catalog
    return unless listed_in_catalog?

    catalog_streams.each do |stream|
      broadcast_prepend_to(*stream, target: "conferences_grid",
                           partial: "conferences/catalog_item",
                           locals: { conference: self, highlight: true })
    end
  end

  def broadcast_removal_from_catalog
    catalog_streams.each { |stream| broadcast_remove_to(*stream) }
  end
end
