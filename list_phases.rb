require 'xcodeproj'
project = Xcodeproj::Project.open('ios/Runner.xcodeproj')
runner = project.targets.find { |t| t.name == 'Runner' }
runner.build_phases.each_with_index do |p, i|
  puts "#{i}: #{p.class.name.split('::').last} - #{p.name || (p.respond_to?(:dst_path) ? p.dst_path : 'Unknown')}"
end
