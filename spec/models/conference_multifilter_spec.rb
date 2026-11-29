require "rails_helper"

RSpec.describe Conference, type: :model do
  describe ".filtered: несколько значений индексации" do
    let!(:only_scopus)   { create(:conference, title: "Alpha Scopus", is_scopus: true) }
    let!(:only_elibrary) { create(:conference, title: "Beta eLibrary", is_elibrary: true) }
    let!(:both)          { create(:conference, title: "Gamma Both", is_scopus: true, is_elibrary: true) }
    let!(:none)          { create(:conference, title: "Delta None") }

    context "когда выбраны Scopus и eLibrary (любая из выбранных)" do
      let(:result) { Conference.filtered(indexing: %w[scopus elibrary]).to_a }

      it "возвращает конференции из любой базы" do
        expect(result).to contain_exactly(only_scopus, only_elibrary, both)
      end

      it "не дублирует конференцию из обеих баз" do
        expect(result.count(both)).to eq(1)
      end
    end

    context "когда выбран режим «все выбранные»" do
      it "возвращает только конференции из обеих баз" do
        expect(Conference.filtered(indexing: %w[scopus elibrary], match: "all")).to contain_exactly(both)
      end
    end

    context "когда в параметрах повторы и мусор" do
      it "игнорирует лишнее и не дублирует" do
        result = Conference.filtered(indexing: %w[scopus scopus мусор], match: "что-то").to_a

        expect(result).to contain_exactly(only_scopus, both)
      end
    end

    context "когда ничего не выбрано" do
      it "возвращает все конференции каталога" do
        expect(Conference.filtered({})).to contain_exactly(only_scopus, only_elibrary, both, none)
      end
    end
  end

  describe ".filtered: несколько городов" do
    let!(:moscow) { create(:conference, title: "Alpha Moscow", location: "Москва", is_scopus: true) }
    let!(:kazan)  { create(:conference, title: "Beta Kazan", location: "Казань") }
    let!(:spb)    { create(:conference, title: "Gamma SPB", location: "Санкт-Петербург", is_scopus: true) }

    context "когда выбрано два города" do
      it "возвращает конференции обоих городов" do
        expect(Conference.filtered(location: %w[Москва Казань])).to contain_exactly(moscow, kazan)
      end
    end

    context "когда город передан одной строкой (старая ссылка)" do
      it "работает как раньше" do
        expect(Conference.filtered(location: "Казань")).to contain_exactly(kazan)
      end
    end

    context "когда в списке пустые значения и повторы" do
      it "игнорирует их" do
        expect(Conference.filtered(location: [ "", "Москва", "Москва" ])).to contain_exactly(moscow)
      end
    end

    context "когда города сочетаются с индексацией" do
      it "применяет оба фильтра сразу" do
        expect(Conference.filtered(location: %w[Москва Казань], indexing: %w[scopus])).to contain_exactly(moscow)
      end
    end

    context "когда городов слишком много" do
      it "учитывает не больше допустимого числа" do
        many = Array.new(Conference::MAX_FILTER_VALUES + 5) { |i| "Город #{i}" }

        expect(Conference.normalize_locations(many).size).to eq(Conference::MAX_FILTER_VALUES)
      end
    end
  end

  describe "потоки живого каталога" do
    context "когда значения индексации в другом порядке или с повторами" do
      it "дают один и тот же поток" do
        expect(Conference.catalog_stream(indexing: %w[scopus elibrary]))
          .to eq(Conference.catalog_stream(indexing: %w[elibrary scopus scopus]))
      end
    end

    context "когда режим «все выбранные»" do
      it "отличается от режима «любая»" do
        expect(Conference.catalog_stream(indexing: %w[scopus elibrary], match: "all"))
          .not_to eq(Conference.catalog_stream(indexing: %w[scopus elibrary]))
      end
    end

    context "когда конференция в обеих базах" do
      it "входит в 10 потоков (5 вариантов индексации × 2 варианта города)" do
        conference = build(:conference, is_scopus: true, is_elibrary: true, location: "Москва")

        expect(conference.catalog_streams.size).to eq(10)
      end
    end

    context "когда индексации нет" do
      it "входит только в общий поток и в поток своего города" do
        conference = build(:conference, location: "Москва")

        expect(conference.catalog_streams.size).to eq(2)
      end
    end

    context "когда зритель выбрал два города и обе базы" do
      let(:viewer) { Conference.catalog_streams_for(indexing: %w[scopus elibrary], location: %w[Москва Казань]) }

      it "подписан на два потока, по одному на город" do
        expect(viewer.size).to eq(2)
      end

      it "конференция из подходящего города попадает ровно в один из его потоков" do
        conference = build(:conference, is_scopus: true, is_elibrary: true, location: "Москва")

        expect((viewer & conference.catalog_streams).size).to eq(1)
      end

      it "конференция из другого города не попадает ни в один" do
        conference = build(:conference, is_scopus: true, location: "Санкт-Петербург")

        expect(viewer & conference.catalog_streams).to be_empty
      end
    end
  end
end
