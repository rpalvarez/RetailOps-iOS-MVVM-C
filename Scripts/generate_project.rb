#!/usr/bin/env ruby
require "xcodeproj"

root = File.expand_path("..", __dir__)
project_path = File.join(root, "RetailOps.xcodeproj")
project = Xcodeproj::Project.new(project_path)
project.root_object.attributes["LastSwiftUpdateCheck"] = "2660"
project.root_object.attributes["LastUpgradeCheck"] = "2660"

app = project.new_target(:application, "RetailOps", :ios, "17.0")
tests = project.new_target(:unit_test_bundle, "RetailOpsTests", :ios, "17.0")
ui_tests = project.new_target(:ui_test_bundle, "RetailOpsUITests", :ios, "17.0")
tests.add_dependency(app)
ui_tests.add_dependency(app)

def add_files(project, target, root, folder, resources: false)
  Dir.glob(File.join(root, folder, "**", "*"), File::FNM_DOTMATCH).sort.each do |path|
    next unless File.file?(path)
    relative = path.delete_prefix(root + "/")
    ref = project.main_group.new_file(relative)
    if resources || %w[.plist .json .xcassets].include?(File.extname(path))
      target.resources_build_phase.add_file_reference(ref) unless File.extname(path) == ".plist"
    elsif File.extname(path) == ".swift"
      target.source_build_phase.add_file_reference(ref)
    end
  end
end

add_files(project, app, root, "RetailOps")
add_files(project, tests, root, "RetailOpsTests")
add_files(project, ui_tests, root, "RetailOpsUITests")

app.build_configurations.each do |config|
  config.build_settings.merge!({
    "PRODUCT_BUNDLE_IDENTIFIER" => "com.rpalvarez.RetailOps",
    "INFOPLIST_FILE" => "RetailOps/Resources/Info.plist",
    "GENERATE_INFOPLIST_FILE" => "NO",
    "SWIFT_VERSION" => "5.0",
    "TARGETED_DEVICE_FAMILY" => "1,2",
    "CODE_SIGN_STYLE" => "Automatic",
    "CURRENT_PROJECT_VERSION" => "1",
    "MARKETING_VERSION" => "1.0"
  })
end
[tests, ui_tests].each do |target|
  target.build_configurations.each do |config|
    config.build_settings.merge!({
      "PRODUCT_BUNDLE_IDENTIFIER" => "com.rpalvarez.#{target.name}",
      "GENERATE_INFOPLIST_FILE" => "YES",
      "SWIFT_VERSION" => "5.0",
      "TEST_HOST" => target == tests ? "$(BUILT_PRODUCTS_DIR)/RetailOps.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/RetailOps" : nil,
      "BUNDLE_LOADER" => target == tests ? "$(TEST_HOST)" : nil,
      "TEST_TARGET_NAME" => target == ui_tests ? "RetailOps" : nil
    }.compact)
  end
end

scheme = Xcodeproj::XCScheme.new
scheme.add_build_target(app)
scheme.add_build_target(tests)
scheme.add_build_target(ui_tests)
scheme.add_test_target(tests)
scheme.add_test_target(ui_tests)
scheme.set_launch_target(app)
scheme.save_as(project_path, "RetailOps", true)
project.save
puts "Generated #{project_path}"
