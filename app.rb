# encoding: UTF-8
require 'csv'
require 'set'

# Fichiers sources (chemins absolus)
events_csv_path = "/Users/davidpinheiro/Desktop/projet-events-berlin/data/ExportBlock-4acbfbe5-533d-40fb-b212-318b9623e0c7-Part-1/🎉 Events 285cfec520b281b38daec25ffbe8cee9.csv"
genres_csv_path = "/Users/davidpinheiro/Desktop/projet-events-berlin/data/ExportBlock-f655c615-a594-477b-9783-a0e0be96e993-Part-1/🎸 Genres 285cfec520b281b1a633eee0b4000bb8.csv"
event_genres_csv_path = "/Users/davidpinheiro/Desktop/projet-events-berlin/data/ExportBlock-3c10597b-574c-4509-8196-9b7d0350c981-Part-1/🔗 Event Genres 285cfec520b281db95faf80deaa8a617.csv"

# Charger les données avec encodage explicite UTF-8
events = CSV.read(events_csv_path, headers: true, encoding: "bom|utf-8")
genres_rows = CSV.read(genres_csv_path, headers: true, encoding: "bom|utf-8")
event_genres_rows = CSV.read(event_genres_csv_path, headers: true, encoding: "bom|utf-8")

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

events.each do |event|
  title = event['Title']
  next if title.nil?
  if matching_event_titles.include?(title)
    date = event['Date']
    puts "#{title} - #{date}"
    puts "---"
  end
end


