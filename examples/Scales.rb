# Welcome to Sonic Pi
# 🎼 Alle Tonleitern
# Die Tonleitern sind fest im Sonic‑Pi‑Server eingebaut:
# 📌 /usr/lib/sonic-pi/app/server/ruby/lib/sonicpi/scale.rb
# 📌 C:\Program Files\Sonic Pi\app\server\ruby\lib\sonicpi\scale.rb

use_debug false
use_synth_defaults debug: false
set :scopes, false

live_loop :random_scale do
  root = [:c, :cs, :d, :ds, :e, :f, :fs, :g, :gs, :a, :as, :b].choose
  oct  = (0..8).to_a.choose # 0-8
  type = scale_names.choose # Tonleiter (scale)
  s = scale("#{root}#{oct}".to_sym, type)
  s.each_with_index do |n, i|
    pitch  = note_info(n).pitch_class
    octave = note_info(n).octave
    puts "#{type} #{root.upcase} #{oct}: #{pitch} #{octave}"
    # Harmonizer: Akkord aus mehreren Noten der Tonleiter
    chord_notes = [
      # Grundton
      s[i],
      # Terz (skalenbasiert)
      # Der 3. Ton einer Tonleiter vom Grundton aus
      s[(i+2) % s.length],
      # Quinte (skalenbasiert)
      # Der 5. Ton einer Tonleiter vom Grundton aus
      s[(i+4) % s.length]
    ]
    play chord_notes, release: rrand(0.15, 0.3)
    sleep 0.3
  end
end

