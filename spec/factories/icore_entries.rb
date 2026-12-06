FactoryBot.define do
  factory :icore_entry do
    sequence(:title) { |n| "International Conference on Testing #{n}" }
    sequence(:acronym) { |n| "ICT#{n}" }
    source { IcoreEntry::CURRENT_SOURCE }
    rank { "A" }
  end
end
