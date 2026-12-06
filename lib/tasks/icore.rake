namespace :icore do
  desc "Загрузить список ICORE из CSV: bin/rails icore:import FILE=db/data/icore2026.csv"
  task import: :environment do
    file = ENV.fetch("FILE", "db/data/icore2026.csv")
    count = IcoreImporter.new(Rails.root.join(file)).call
    puts "Загружено записей ICORE: #{count}"
  end

  desc "Пересчитать значки ICORE у всех конференций"
  task rematch: :environment do
    Conference.find_each(&:rematch_icore!)
    puts "Готово"
  end
end
