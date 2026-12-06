require "rails_helper"

RSpec.describe Conference, type: :model do
  describe "значок ICORE" do
    let!(:entry) do
      create(:icore_entry, title: "International Conference on Concurrency Theory", acronym: "CONCUR", rank: "B")
    end

    context "когда название совпадает со списком" do
      it "привязывает запись и ставит отметку проверки" do
        conference = create(:conference, title: "International Conference on Concurrency Theory 2027")

        expect(conference.icore_entry).to eq(entry)
        expect(conference.icore_checked_at).to be_present
      end
    end

    context "когда конференции нет в списке" do
      it "помечается как проверенная, но без записи" do
        conference = create(:conference, title: "Неизвестная конференция")

        expect(conference.icore_entry).to be_nil
        expect(conference.icore_checked_at).to be_present
      end
    end

    context "когда организатор указал аббревиатуру" do
      it "находит запись по ней" do
        conference = create(:conference, title: "Другое название", acronym: "CONCUR")

        expect(conference.icore_entry).to eq(entry)
      end
    end

    context "когда название конференции меняют" do
      it "пересчитывает совпадение" do
        conference = create(:conference, title: "Другое название")

        conference.update!(title: entry.title)

        expect(conference.reload.icore_entry).to eq(entry)
      end
    end

    context "когда список ICORE обновили" do
      it "rematch_icore! подхватывает новые записи" do
        conference = create(:conference, title: "Brand New Conference")
        new_entry = create(:icore_entry, title: "Brand New Conference", rank: "A")

        conference.rematch_icore!

        expect(conference.reload.icore_entry).to eq(new_entry)
      end
    end
  end
end
