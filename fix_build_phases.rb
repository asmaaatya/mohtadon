require 'xcodeproj'

project_path = 'ios/Runner.xcodeproj'
project = Xcodeproj::Project.open(project_path)

runner_target = project.targets.find { |t| t.name == 'Runner' }

if runner_target
  # Find the Embed Foundation Extensions phase (it's a CopyFilesBuildPhase for App Extensions)
  embed_phase = runner_target.build_phases.find do |phase|
    phase.is_a?(Xcodeproj::Project::Object::PBXCopyFilesBuildPhase) && phase.name == 'Embed Foundation Extensions'
  end

  # Find the [CP] Embed Pods Frameworks phase
  pods_phase = runner_target.build_phases.find do |phase|
    phase.is_a?(Xcodeproj::Project::Object::PBXShellScriptBuildPhase) && phase.name == '[CP] Embed Pods Frameworks'
  end

  if embed_phase && pods_phase
    puts "Found both phases. Reordering..."
    # Remove embed_phase from current position
    runner_target.build_phases.delete(embed_phase)
    
    # Insert embed_phase right before pods_phase
    pods_index = runner_target.build_phases.index(pods_phase)
    runner_target.build_phases.insert(pods_index, embed_phase)
    
    project.save
    puts "Successfully fixed the build phase cycle issue!"
  else
    puts "Could not find the necessary build phases."
    if !embed_phase
      puts "Embed phase not found."
      runner_target.build_phases.each { |p| puts "- #{p.class}: #{p.name}" }
    end
  end
else
  puts "Runner target not found."
end
