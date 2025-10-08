# encoding: UTF-8
require 'csv'
require 'set'
require 'date'

# Fichiers sources (chemins absolus)
events_csv_path = "/Users/davidpinheiro/Desktop/projet-events-berlin/data/ExportBlock-4acbfbe5-533d-40fb-b212-318b9623e0c7-Part-1/🎉 Events 285cfec520b281b38daec25ffbe8cee9.csv"
genres_csv_path = "/Users/davidpinheiro/Desktop/projet-events-berlin/data/ExportBlock-f655c615-a594-477b-9783-a0e0be96e993-Part-1/🎸 Genres 285cfec520b281b1a633eee0b4000bb8.csv"
event_genres_csv_path = "/Users/davidpinheiro/Desktop/projet-events-berlin/data/ExportBlock-3c10597b-574c-4509-8196-9b7d0350c981-Part-1/🔗 Event Genres 285cfec520b281db95faf80deaa8a617.csv"
venues_csv_path = "/Users/davidpinheiro/Desktop/projet-events-berlin/data/ExportBlock-844570cb-6ce7-4d3e-bdaf-9131b607f8f1-Part-1/🏛️ Venues 285cfec520b281e2b5eacaf3af386ad2.csv"

# Charger les données avec encodage explicite UTF-8
events = CSV.read(events_csv_path, headers: true, encoding: "bom|utf-8")
genres_rows = CSV.read(genres_csv_path, headers: true, encoding: "bom|utf-8")
event_genres_rows = CSV.read(event_genres_csv_path, headers: true, encoding: "bom|utf-8")
venues_rows = CSV.read(venues_csv_path, headers: true, encoding: "bom|utf-8")

# Extraire la liste des genres (colonne 'Label')
genre_labels = genres_rows.map { |row| row['Label'] }.compact.uniq

# Afficher le menu des genres
puts "Quel genre musical cherches-tu ?"
genre_labels.each_with_index do |label, idx|
  puts "#{idx + 1} - #{label}"
end
print "> "
choice = STDIN.gets&.chomp.to_s
choice = '1' if choice.strip.empty?

# Résoudre le choix (numérique ou libellé exact, insensible à la casse)
selected_label = nil
if choice.match?(/^\d+$/)
  index = choice.to_i - 1
  selected_label = genre_labels[index] if index >= 0 && index < genre_labels.length
else
  selected_label = genre_labels.find { |l| l.downcase == choice.downcase }
end

if selected_label.nil?
  puts "Sélection invalide."
  exit 1
end

# Fonctions utilitaires pour nettoyer les valeurs Notion de type "Valeur (https://...)"
def strip_notion(value)
  return nil if value.nil?
  value.split(' (http').first.strip
end

# Construire l'ensemble des titres d'événements correspondant au genre choisi
matching_event_titles = event_genres_rows
  .select { |row| strip_notion(row['Genre']) == selected_label }
  .map { |row| strip_notion(row['Event']) }
  .compact
  .to_set

puts "\n=== Événements #{selected_label} ==="

# Parseur simple pour dates françaises comme "6 juin 2025"
FR_MONTHS = {
  'janvier' => 1, 'février' => 2, 'fevrier' => 2, 'mars' => 3, 'avril' => 4, 'mai' => 5,
  'juin' => 6, 'juillet' => 7, 'août' => 8, 'aout' => 8, 'septembre' => 9,
  'octobre' => 10, 'novembre' => 11, 'décembre' => 12, 'decembre' => 12
}

def parse_french_date(value)
  return nil if value.nil?
  str = value.to_s.strip.downcase
  # ex: "6 juin 2025" => [6, "juin", 2025]
  if str =~ /^(\d{1,2})\s+([a-zéûùôîïëàäâç]+)\s+(\d{4})$/
    day = Regexp.last_match(1).to_i
    month_name = Regexp.last_match(2)
    year = Regexp.last_match(3).to_i
    month = FR_MONTHS[month_name]
    return Date.new(year, month, day) if month
  end
  nil
end

# Filtrer uniquement les événements à venir
today = Date.today

events.each do |event|
  title = event['Title']
  next if title.nil?
  next unless matching_event_titles.include?(title)

  raw_date = event['Date']
  event_date = parse_french_date(raw_date)
  next if event_date.nil?
  next if event_date < today

  # Résoudre le lieu à partir du CSV (comparaison sur le nom)
  venue_name = strip_notion(event['Venue'])
  venue_row = venues_rows.find { |v| v['Name'] == venue_name }

  puts "#{title} - #{raw_date}"
  puts "📍 Lieu: #{venue_row ? venue_row['Name'] : venue_name}" if venue_name
  puts "---"
end


