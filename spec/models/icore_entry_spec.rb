require "rails_helper"

RSpec.describe IcoreEntry, type: :model do
  describe ".normalize_title" do
    context "когда в названии год и номер" do
      it "убирает их" do
        expect(described_class.normalize_title("25th International Conference on Data Mining 2026"))
          .to eq("international conference on data mining")
      end
    end

    context "когда отличаются регистр и знаки препинания" do
      it "приводит названия к одному виду" do
        expect(described_class.normalize_title("INTERNATIONAL  Conference on Data-Mining"))
          .to eq(described_class.normalize_title("International Conference on Data Mining"))
      end
    end
  end

  describe ".find_match" do
    let!(:entry) do
      create(:icore_entry, title: "International Conference on Web Information Systems and Technologies",
                           acronym: "WEBIST", rank: "C")
    end

    context "когда совпадает название (с другим годом и регистром)" do
      it "находит запись" do
        found = described_class.find_match(title: "international conference on web information systems and technologies 2027")

        expect(found).to eq(entry)
      end
    end

    context "когда название другое, но аббревиатура уникальна" do
      it "находит запись по аббревиатуре" do
        expect(described_class.find_match(title: "Другое название", acronym: "webist")).to eq(entry)
      end
    end

    context "когда аббревиатура встречается у двух записей" do
      it "не угадывает и возвращает nil" do
        create(:icore_entry, title: "Second Conference", acronym: "WEBIST")

        expect(described_class.find_match(title: "Другое название", acronym: "WEBIST")).to be_nil
      end
    end

    context "когда запись относится к другому списку" do
      it "её не учитывает" do
        old = create(:icore_entry, title: "Old Conference", source: "CORE2023")

        expect(described_class.find_match(title: old.title)).to be_nil
      end
    end

    context "когда совпадений нет" do
      it "возвращает nil" do
        expect(described_class.find_match(title: "Неизвестная конференция")).to be_nil
      end
    end
  end
end
