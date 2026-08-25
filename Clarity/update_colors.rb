require 'fileutils'

def process_file(path)
  content = File.read(path)
  
  # Structural
  content.gsub!(/Color\(red: 0\.04, green: 0\.04, blue: 0\.07\)/, 'Color.appBackground')
  content.gsub!(/Color\(red: 0\.08, green: 0\.08, blue: 0\.12\)/, 'Color.cardSurface')
  content.gsub!(/Color\(red: 0\.09, green: 0\.09, blue: 0\.13\)/, 'Color.cardSurface')
  content.gsub!(/Color\(red: 0\.09, green: 0\.09, blue: 0\.14\)/, 'Color.cardSurface')
  content.gsub!(/Color\(red: 0\.07, green: 0\.07, blue: 0\.11\)/, 'Color.cardSurface')
  content.gsub!(/Color\(red: 0\.07, green: 0\.07, blue: 0\.12\)/, 'Color.cardSurface')
  content.gsub!(/Color\(red: 0\.06, green: 0\.06, blue: 0\.1\)/, 'Color.appBackground')

  content.gsub!(/\.background\(Color\.black\)/, '.background(Color.appBackground)')
  content.gsub!(/Color\.black\.ignoresSafeArea\(\)/, 'Color.appBackground.ignoresSafeArea()')

  content.gsub!(/\.background\(Color\.white\.opacity\(0\.0[34]\)\)/, '.background(Color.secondaryCTA)')
  content.gsub!(/\.background\(Color\.white\.opacity\(0\.0[678]\)\)/, '.background(Color.cardBorder.opacity(0.4))')
  content.gsub!(/\.fill\(Color\.white\.opacity\(0\.0[67]\)\)/, '.fill(Color.cardBorder.opacity(0.4))')
  content.gsub!(/\.stroke\(Color\.white\.opacity\(0\.0[678]\)/, '.stroke(Color.cardBorder')

  # Text colors
  content.gsub!(/\.foregroundColor\(\.white\)/, '.foregroundColor(.textPrimary)')
  content.gsub!(/\.foregroundColor\(\.white\.opacity\(0\.[89]\d*\)\)/, '.foregroundColor(.textPrimary)')
  content.gsub!(/\.foregroundColor\(\.white\.opacity\(0\.[567]\d*\)\)/, '.foregroundColor(.textSecondary)')
  content.gsub!(/\.foregroundColor\(\.white\.opacity\(0\.[234]\d*\)\)/, '.foregroundColor(.textTertiary)')

  # Brand & Accent
  content.gsub!(/Color\.cyan/, 'Color.accentCyan')
  content.gsub!(/\.cyan/, '.accentCyan')
  content.gsub!(/Color\.purple/, 'Color.primaryCTA')
  content.gsub!(/\.purple/, '.primaryCTA')
  content.gsub!(/Color\(red: 0\.25, green: 0\.85, blue: 0\.65\)/, 'Color.success')
  content.gsub!(/Color\(red: 0\.3, green: 0\.9, blue: 0\.6\)/, 'Color.success')
  content.gsub!(/Color\.orange/, 'Color.warning')
  content.gsub!(/\.orange/, '.warning')

  # CreateConceptView specific oranges
  content.gsub!(/Color\(red: 1\.0, green: 0\.7, blue: 0\.2\)/, 'Color.warning')
  content.gsub!(/Color\(red: 1\.0, green: 0\.75, blue: 0\.2\)/, 'Color.warning')
  content.gsub!(/Color\(red: 1\.0, green: 0\.65, blue: 0\.1\)/, 'Color.warning')
  content.gsub!(/Color\(red: 1\.0, green: 0\.6, blue: 0\.1\)/, 'Color.warning')

  File.write(path, content)
  puts "Updated #{path}"
end

Dir.glob('Views/**/*.swift').each { |f| process_file(f) }
Dir.glob('Components/**/*.swift').each { |f| process_file(f) }
Dir.glob('Services/**/*.swift').each { |f| process_file(f) }
