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

### --- Génération de la page HTML ---
puts "\n🎨 Génération de la page HTML..."

# Construire un mapping: titre d'événement -> [genres]
event_to_genres = Hash.new { |h, k| h[k] = [] }
event_genres_rows.each do |row|
  ev = strip_notion(row['Event'])
  gn = strip_notion(row['Genre'])
  next if ev.nil? || gn.nil?
  event_to_genres[ev] << gn
end

html = <<-HTML
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Events Berlin - Musique & Culture</title>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body { 
      font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
      background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
      padding: 20px;
    }
    .container { max-width: 1200px; margin: 0 auto; }
    h1 { 
      color: white; 
      text-align: center; 
      font-size: 48px;
      margin-bottom: 40px;
      text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
    }
    .events-grid { 
      display: grid;
      grid-template-columns: repeat(auto-fill, minmax(350px, 1fr));
      gap: 25px;
    }
    .event { 
      background: white;
      padding: 25px;
      border-radius: 15px;
      box-shadow: 0 8px 16px rgba(0,0,0,0.2);
      transition: transform 0.3s ease;
    }
    .event:hover { transform: translateY(-5px); }
    .event h2 { 
      color: #2c3e50;
      margin-bottom: 15px;
      font-size: 24px;
    }
    .event-info { 
      color: #555;
      line-height: 1.8;
      margin-bottom: 15px;
    }
    .event-info div { margin: 8px 0; }
    .price { 
      color: #27ae60;
      font-weight: bold;
      font-size: 18px;
    }
    .description { 
      color: #666;
      font-size: 14px;
      line-height: 1.6;
      margin-top: 15px;
      padding-top: 15px;
      border-top: 1px solid #eee;
    }
    .genre-tag {
      display: inline-block;
      background: #667eea;
      color: white;
      padding: 4px 12px;
      border-radius: 20px;
      font-size: 12px;
      margin-right: 5px;
      margin-top: 10px;
    }
    .thumb {
      width: 100%;
      height: 180px;
      object-fit: cover;
      border-radius: 10px;
      margin-bottom: 12px;
    }
  </style>
  </head>
  <body>
    <div class="container">
      <h1>🎵 Events à Berlin</h1>
      <div class="events-grid">
  HTML

# Trier les événements par date (utilise le parseur FR; met en dernier si date invalide)
sorted_events = events.sort_by do |e|
  d = parse_french_date(e['Date'])
  d || Date.new(9999, 12, 31)
end

# Rendre toutes les cartes d'événements
sorted_events.each do |event|
  title = event['Title']
  next if title.nil? || title.strip.empty?

  date = event['Date']
  time = event['Time']
  price = event['Price']
  capacity = event['Capacity']
  description = event['Description']
  image_url = event['Image URL']

  venue_name = strip_notion(event['Venue'])
  venue_row = venues_rows.find { |v| v['Name'] == venue_name }

  genres_for_event = event_to_genres[title] || []

  html << <<-EVENT
        <div class="event">
          #{image_url && !image_url.empty? ? "<img class=\"thumb\" src=\"#{image_url}\" alt=\"#{title}\">" : ""}
          <h2>#{title}</h2>
          <div class="event-info">
            <div>📅 #{date}#{time && !time.empty? ? " à #{time}" : ""}</div>
            <div>📍 #{venue_row ? venue_row['Name'] : (venue_name || 'Lieu à confirmer')}</div>
            <div>💰 <span class="price">#{price}</span></div>
            <div>👥 Capacité: #{capacity} personnes</div>
          </div>
          <div>
  EVENT

  genres_for_event.uniq.each do |g|
    html << "<span class=\"genre-tag\">#{g}</span>"
  end

  html << <<-EVENT
          </div>
          <div class="description">#{description}</div>
        </div>
  EVENT
end

html << <<-HTML
      </div>
    </div>
  </body>
  </html>
HTML

File.write('/Users/davidpinheiro/Desktop/projet-events-berlin/index.html', html)
puts "✅ Fichier index.html généré avec succès !"
puts "🌐 Ouvre-le dans ton navigateur : open index.html"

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


