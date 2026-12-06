require "rails_helper"
require "tempfile"

RSpec.describe IcoreImporter do
  def csv_file(content)
    file = Tempfile.new([ "icore", ".csv" ])
    file.write(content)
    file.close
    file
  end

  let(:headerless_csv) do
    csv_file(<<~CSV)
      2172, International Conference on Advanced Communications and Computation,INFOCOMP,ICORE2026,Unranked,Yes,46,,
      2189," International Conference on Ambient Systems, Networks and Technologies",ANT,ICORE2026,Unranked,Yes,4606,,
      2264,AAAI Conference on Human Computation and Crowdsourcing,HCOMP,ICORE2026,B,Yes,4608,4605,
      973,International Conference on Concurrency Theory,CONCUR,CORE2023,A,Yes,4613,,
    CSV
  end

  context "когда файл без строки заголовков (как выгрузка с портала)" do
    it "загружает записи текущего списка и пропускает старые" do
      expect(described_class.new(headerless_csv.path).call).to eq(3)
      expect(IcoreEntry.pluck(:source).uniq).to eq([ "ICORE2026" ])
    end

    it "убирает пробелы вокруг названий и сохраняет запятые внутри них" do
      described_class.new(headerless_csv.path).call

      expect(IcoreEntry.find_by(acronym: "ANT").title)
        .to eq("International Conference on Ambient Systems, Networks and Technologies")
      expect(IcoreEntry.find_by(acronym: "INFOCOMP").title)
        .to eq("International Conference on Advanced Communications and Computation")
    end

    it "сохраняет ранг и номер на портале" do
      described_class.new(headerless_csv.path).call
      entry = IcoreEntry.find_by(acronym: "HCOMP")

      expect(entry.rank).to eq("B")
      expect(entry.external_id).to eq(2264)
      expect(entry.portal_url).to eq("https://portal.core.edu.au/conf-ranks/2264/")
      expect(IcoreEntry.find_by(acronym: "ANT")).to be_unranked
    end
  end

  context "когда загрузку выполняют повторно" do
    it "не создаёт дубли" do
      described_class.new(headerless_csv.path).call

      expect { described_class.new(headerless_csv.path).call }.not_to change(IcoreEntry, :count)
    end
  end

  context "когда в базе уже есть конференция из списка" do
    it "ставит ей значок после загрузки" do
      conference = create(:conference, title: "AAAI Conference on Human Computation and Crowdsourcing")
      expect(conference.icore_entry).to be_nil

      described_class.new(headerless_csv.path).call

      expect(conference.reload.icore_entry.rank).to eq("B")
    end
  end

  context "когда файл со строкой заголовков" do
    it "находит колонки по названиям" do
      with_headers = csv_file("Id,Title,Acronym,Source,Rank\n1,Some Conference,SC,ICORE2026,A*\n")

      expect(described_class.new(with_headers.path).call).to eq(1)
      expect(IcoreEntry.find_by(acronym: "SC").rank).to eq("A*")
    end
  end

  context "когда в файле неизвестные колонки" do
    it "останавливается с понятным сообщением" do
      bad = csv_file("Foo,Bar\n1,2\n")

      expect { described_class.new(bad.path).call }
        .to raise_error(IcoreImporter::FormatError, /нет колонок: title, rank/)
    end
  end
end
