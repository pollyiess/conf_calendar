require "rails_helper"

RSpec.describe "Фильтры каталога", type: :request do
  let!(:only_scopus) { create(:conference, title: "Alpha Scopus", is_scopus: true, location: "Москва") }
  let!(:both)        { create(:conference, title: "Gamma Both", is_scopus: true, is_elibrary: true, location: "Казань") }
  let!(:none)        { create(:conference, title: "Delta None", location: "Санкт-Петербург") }

  def frame_headers
    { "Turbo-Frame" => "conferences_list" }
  end

  describe "Happy path" do
    context "когда выбраны обе базы" do
      before { get conferences_path, params: { indexing: %w[scopus elibrary] }, headers: frame_headers }

      it "показывает конференции из любой базы" do
        expect(response.body).to include("Alpha Scopus", "Gamma Both")
        expect(response.body).not_to include("Delta None")
      end

      it "показывает конференцию из обеих баз один раз" do
        expect(response.body.scan("Gamma Both").size).to eq(1)
      end
    end

    context "когда выбрано два города" do
      it "показывает конференции только этих городов" do
        get conferences_path, params: { location: %w[Москва Казань] }, headers: frame_headers

        expect(response.body).to include("Alpha Scopus", "Gamma Both")
        expect(response.body).not_to include("Delta None")
      end
    end

    context "когда фильтры не выбраны" do
      it "показывает названия фильтров без счётчиков" do
        get conferences_path

        expect(response.body).to include(">Индексация<", ">Город<")
        expect(response.body).not_to match(/data-dropdown-target="pill" data-active/)
      end
    end

    context "когда выбраны значения" do
      it "показывает на таблетках выбранное значение и количество" do
        get conferences_path, params: { indexing: %w[scopus elibrary], location: %w[Москва] }

        expect(response.body).to include(">Индексация: 2<", ">Город: Москва<")
        expect(response.body.scan(/data-dropdown-target="pill" data-active/).size).to eq(2)
      end
    end
  end

  describe "Ветка 1: старые ссылки с одним значением" do
    it "по-прежнему работают" do
      get conferences_path, params: { indexing: "scopus", location: "Казань" }, headers: frame_headers

      expect(response.body).to include("Gamma Both")
      expect(response.body).not_to include("Alpha Scopus")
    end
  end

  describe "Ветка 2: мусор в параметрах" do
    it "не падает" do
      get conferences_path, params: { indexing: [ "x" ], location: { a: 1 }, match: "zzz" }, headers: frame_headers

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Alpha Scopus", "Gamma Both", "Delta None")
    end
  end
end
