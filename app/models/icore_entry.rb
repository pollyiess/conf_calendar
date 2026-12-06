class IcoreEntry < ApplicationRecord
  CURRENT_SOURCE = "ICORE2026".freeze
  TOP_RANKS = %w[A* A B C].freeze
  UNRANKED = "Unranked".freeze

  has_many :conferences, dependent: :nullify

  before_validation :build_keys

  validates :source, :title, :rank, :normalized_title, presence: true
  validates :title, uniqueness: { scope: :source }

  def self.normalize_title(text)
    text.to_s.downcase
        .gsub(/\b(?:19|20)\d{2}\b/, " ")
        .gsub(/\b\d+(?:st|nd|rd|th)\b/, " ")
        .gsub(/[^\p{L}\p{N}]+/, " ")
        .squish
  end

  def self.find_match(title:, acronym: nil, source: CURRENT_SOURCE)
    entries = where(source: source)
    entries.find_by(normalized_title: normalize_title(title)) || find_by_unique_acronym(entries, acronym)
  end

  def self.find_by_unique_acronym(entries, acronym)
    key = acronym.to_s.strip.downcase
    return if key.blank?

    matches = entries.where(acronym_key: key).limit(2).to_a
    matches.first if matches.size == 1
  end
  private_class_method :find_by_unique_acronym

  def ranked?
    TOP_RANKS.include?(rank)
  end

  def portal_url
    "https://portal.core.edu.au/conf-ranks/#{external_id}/" if external_id
  end

  def unranked?
    rank == UNRANKED
  end

  def badge_text
    unranked? ? "В ICORE · без ранга" : "ICORE #{rank}"
  end

  def badge_title
    return "Конференция есть в списке #{source}, но ранг ей не присвоен" if unranked?

    "Рейтинг ICORE (#{source}): #{rank}"
  end

  private

  def build_keys
    self.normalized_title = self.class.normalize_title(title)
    self.acronym_key = acronym.to_s.strip.downcase.presence
  end
end
