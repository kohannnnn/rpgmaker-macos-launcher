#!/usr/bin/env ruby

require "fileutils"
require "xcodeproj"

ROOT = File.expand_path("..", __dir__)
PROJECT_PATH = File.join(ROOT, "RPGMakerLauncher.xcodeproj")

FileUtils.rm_rf(PROJECT_PATH)

project = Xcodeproj::Project.new(PROJECT_PATH)
project.root_object.attributes["LastSwiftUpdateCheck"] = "2650"
project.root_object.attributes["LastUpgradeCheck"] = "2650"

app_group = project.main_group.new_group("RPGMakerLauncher", "RPGMakerLauncher")
tests_group = project.main_group.new_group("RPGMakerLauncherTests", "RPGMakerLauncherTests")
runtime_group = project.main_group.new_group("Runtime", "Runtime")

app_target = project.new_target(:application, "RPGMakerLauncher", :osx, "13.0")
test_target = project.new_target(:unit_test_bundle, "RPGMakerLauncherTests", :osx, "13.0")
test_target.add_dependency(app_target)

def add_swift_files(group, target, directory)
  Dir.glob(File.join(directory, "**", "*.swift")).sort.each do |path|
    relative_path = path.delete_prefix("#{directory}/")
    components = relative_path.split("/")
    file_name = components.pop
    destination_group = components.reduce(group) do |current, component|
      current.groups.find { |child| child.display_name == component } || current.new_group(component, component)
    end
    reference = destination_group.new_file(file_name)
    target.add_file_references([reference])
  end
end

add_swift_files(app_group, app_target, File.join(ROOT, "RPGMakerLauncher"))
add_swift_files(tests_group, test_target, File.join(ROOT, "RPGMakerLauncherTests"))

nwjs_reference = runtime_group.new_reference("nwjs")
nwjs_reference.path = "nwjs"
nwjs_reference.source_tree = "<group>"
nwjs_reference.last_known_file_type = "folder"
app_target.resources_build_phase.add_file_reference(nwjs_reference)

app_target.build_configurations.each do |config|
  config.build_settings.merge!(
    "CODE_SIGN_STYLE" => "Automatic",
    "CURRENT_PROJECT_VERSION" => "1",
    "ENABLE_HARDENED_RUNTIME" => "YES",
    "GENERATE_INFOPLIST_FILE" => "YES",
    "INFOPLIST_KEY_CFBundleDisplayName" => "RPG Maker MV/MZ Launcher",
    "MARKETING_VERSION" => "1.0",
    "PRODUCT_BUNDLE_IDENTIFIER" => "com.example.RPGMakerLauncher",
    "PRODUCT_NAME" => "$(TARGET_NAME)",
    "SWIFT_VERSION" => "5.0"
  )
end

test_target.build_configurations.each do |config|
  config.build_settings.merge!(
    "BUNDLE_LOADER" => "$(TEST_HOST)",
    "CODE_SIGN_STYLE" => "Automatic",
    "GENERATE_INFOPLIST_FILE" => "YES",
    "PRODUCT_BUNDLE_IDENTIFIER" => "com.example.RPGMakerLauncherTests",
    "SWIFT_VERSION" => "5.0",
    "TEST_HOST" => "$(BUILT_PRODUCTS_DIR)/RPGMakerLauncher.app/Contents/MacOS/RPGMakerLauncher"
  )
end

project.build_configurations.each do |config|
  config.build_settings["MACOSX_DEPLOYMENT_TARGET"] = "13.0"
end

project.save

scheme = Xcodeproj::XCScheme.new
scheme.configure_with_targets(app_target, test_target, launch_target: true)
scheme.save_as(PROJECT_PATH, "RPGMakerLauncher", true)

puts "Generated #{PROJECT_PATH}"
