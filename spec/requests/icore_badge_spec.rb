require "rails_helper"

RSpec.describe "Значок ICORE", type: :request do
  let!(:entry) { create(:icore_entry, title: "Ranked Conference", acronym: "RANKED", rank: "A*") }

  context "когда конференция есть в списке ICORE" do
    let!(:conference) { create(:conference, title: "Ranked Conference") }

    it "показывает ранг на странице и в списке" do
      get conference_path(conference)
      expect(response.body).to include("ICORE A*")

      get conferences_path
      expect(response.body).to include("ICORE A*")
    end
  end

  context "когда конференции нет в списке ICORE" do
    let!(:conference) { create(:conference, title: "Unlisted Conference") }

    it "показывает серую пометку" do
      get conference_path(conference)

      expect(response.body).to include("Нет в ICORE")
    end
  end

  context "когда организатор создаёт конференцию с аббревиатурой" do
    let(:author) { create(:user) }

    before { sign_in author }

    it "значок определяется автоматически" do
      post conferences_path, params: { conference: {
        title: "Совсем другое название", acronym: "RANKED", description: "Описание", location: "Казань",
        start_date: Date.current + 30, end_date: Date.current + 32, submission_deadline: Date.current + 15,
        website_url: "https://example.com"
      } }

      expect(Conference.last.icore_entry).to eq(entry)
    end

    it "нельзя подсунуть свой ранг через параметры" do
      post conferences_path, params: { conference: {
        title: "Unlisted", icore_entry_id: entry.id, description: "Описание", location: "Казань",
        start_date: Date.current + 30, end_date: Date.current + 32, submission_deadline: Date.current + 15,
        website_url: "https://example.com"
      } }

      expect(Conference.last.icore_entry).to be_nil
    end
  end

  context "когда конференция есть в списке, но ранг ей не присвоен" do
    let!(:unranked) { create(:icore_entry, title: "Listed Without Rank", rank: "Unranked") }
    let!(:conference) { create(:conference, title: "Listed Without Rank") }

    it "показывает значок «без ранга», а не «Нет в ICORE»" do
      get conference_path(conference)

      expect(response.body).to include("В ICORE · без ранга")
      expect(response.body).not_to include("Нет в ICORE")
    end
  end
end
