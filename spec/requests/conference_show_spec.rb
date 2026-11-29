require "rails_helper"

RSpec.describe "Страница конференции", type: :request do
  context "когда в базе обычная ссылка" do
    it "показывает кнопку «Подать заявку»" do
      conference = create(:conference, website_url: "https://example.com")
      get conference_path(conference)

      expect(response.body).to include("Подать заявку")
    end
  end

  context "когда в базе опасная ссылка (в обход валидации)" do
    it "не выводит её на страницу" do
      conference = create(:conference)
      conference.update_column(:website_url, "javascript:alert(1)")
      get conference_path(conference)

      expect(response.body).not_to include("javascript:alert(1)")
      expect(response.body).not_to include("Подать заявку")
    end
  end
end
