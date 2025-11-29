require 'rspec/core/rake_task'

RSpec::Core::RakeTask.new(:spec) do |t|
  t.pattern = 'spec/**/*_spec.rb'
  t.rspec_opts = ['--color', '--format', 'documentation']
end

task default: :spec

desc 'Run tests'
task test: :spec

desc 'Run tests with verbose output'
task :spec_verbose do
  sh 'bundle exec rspec --format documentation --profile 10'
end

desc 'Run a specific test file'
task :spec_file, [:file] do |_t, args|
  if args[:file]
    sh "bundle exec rspec #{args[:file]}"
  else
    puts 'Usage: rake spec_file[spec/tetromino_spec.rb]'
  end
end

desc 'Start the Telnetris server'
task :server, [:port] do |_t, args|
  port = args[:port] || '2323'
  sh "ruby bin/server #{port}"
end

desc 'Show test coverage (requires simplecov)'
task :coverage do
  ENV['COVERAGE'] = 'true'
  Rake::Task[:spec].invoke
end
