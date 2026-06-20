require 'xcodeproj'
project = Xcodeproj::Project.open('ios/Runner.xcodeproj')
runner = project.targets.find { |t| t.name == 'Runner' }

embed_phase = runner.build_phases.find do |phase|
  phase.is_a?(Xcodeproj::Project::Object::PBXCopyFilesBuildPhase) && phase.name == 'Embed Foundation Extensions'
end

frameworks_phase = runner.build_phases.find do |phase|
  phase.is_a?(Xcodeproj::Project::Object::PBXFrameworksBuildPhase)
end

if embed_phase && frameworks_phase
  runner.build_phases.delete(embed_phase)
  
  # Insert right after Frameworks phase
  fw_index = runner.build_phases.index(frameworks_phase)
  runner.build_phases.insert(fw_index + 1, embed_phase)
  
  project.save
  puts "Moved Embed Foundation Extensions after Frameworks phase."
else
  puts "Could not find either embed phase or frameworks phase."
end
