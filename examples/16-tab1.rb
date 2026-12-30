# Welcome to Sonic Pi
# Letz make a 16/16 beat 🌴🪘
# dito bonito bedeutet schön gesagt
# und dito bonita bedeutet hübsch (… laut Google Translate!)
# TODO: nach BPMs ohne Stromschläge suchen?!
#       2nd change the beat ???
#       Dann die Note(n)! Dann die Melodie?

use_debug false
# Hinweis: set und get ermöglichen in Sonic Pi die gemeinsame Nutzung
# von Werten zwischen verschiedenen Live-Loops und Tabs/Buffer.
set :bpm, get(:bpm) || 140 # orig: 140

# Note in (e-)Moll für ACID; die meisten Tracks sind in Moll
# Bestimmte Noten werden technisch nicht anders möglich,
# lauter und/oder mit mehr Bass/Druck ausgegeben
# (Siehe auch: cutoff: ???)
base_note = [:c, :cs, :d, :ds, :e, :f, :fs, :g, :gs, :a, :as, :b].choose # orig: :e2

# rhythmische Slide- und Accent-Verteilung
define :get_flags do |pattern|
  pattern.map do |p|
    slide  = one_in(p > 3 ? 3 : 8)
    accent = one_in(p > 5 ? 2 : 6)
    {slide: slide, accent: accent}
  end.ring
end

define :acid_303 do |note, slide: false, accent: false|
  cutoff_base = accent ? rrand(105, 120) : rrand(70, 95)
  res_base    = accent ? 0.98 : 0.70
  # das Wabern (!!!)
  release_len = slide ? 0.25 : 0.135
  # Amp(litude)/Lautstärkenwelle
  amp_wave = (range 0.1, 0.2, step: 0.025).mirror.tick
  play note,
    synth: :tb303,
    release: release_len,
    cutoff: cutoff_base,
    res: res_base,
    wave: 1,
    # Werte mit 2 usw. multipizieren
    # oder durch 2 usw. dividieren
    amp: amp_wave + (accent ? 0.40 : 0.275)
end

# typisches ACID/Goa Shaman Pattern
# TODO: Das pattern in einer Funktion (global) drehen ...
# ... zumindest Zeile 0 und 2
pattern = [ # 16tel
            0,2,4,7, # Zeile 0
            0,3,5,8,
            0,4,6,9, # Zeile 2
            0,3,5,8
            ]

live_loop :bass do
  use_bpm get(:bpm)
  pattern.length.times do |i| # 16tel
    flags = get_flags(pattern)
    n = base_note + pattern[i]
    acid_303 n, slide: flags[i][:slide], accent: flags[i][:accent]
    sleep 0.25 # 16tel
  end
end

# BPM-Wave (Fade)
live_loop :bpm_wave do
  sync :bass
  start = get(:bpm) || 140
  stop  = rrand(138, 148)
  steps = [16,32,64].choose # orig: 64
  duration = [128].choose # orig: 128
  steps.times do |i|
    t = i.to_f / (steps - 1)
    curve = t ** 2 # quadratische Kurve
    bpm = start + (stop - start) * curve
    set :bpm, bpm
    sleep duration.to_f / steps
  end
  sleep rrand(0, [16,32,64,128,256].choose)
end

live_loop :bpm_logger do
  puts "Current BPM: #{get(:bpm)}"
  sleep 1
end

