# frozen_string_literal: true

require_relative "lib/jekyll-commonmark/version"

Gem::Specification.new do |spec|
  spec.name          = "jekyll-commonmark"
  spec.summary       = "CommonMark generator for Jekyll"
  spec.version       = Jekyll::CommonMark::VERSION
  spec.authors       = ["Pat Hawks"]
  spec.email         = "pat@pathawks.com"
  spec.homepage      = "https://github.com/jekyll/jekyll-commonmark"
  spec.licenses      = ["MIT"]

  spec.files         = `git ls-files lib -z`.split("\x0").push("LICENSE", "Readme.md", "History.markdown")
  spec.require_paths = ["lib"]

  spec.required_ruby_version = ">= 3.2", "< 5.0"

  spec.add_runtime_dependency "commonmarker", "~> 2.0"

  spec.add_development_dependency "bundler"
  spec.add_development_dependency "jekyll", ">= 3.7", "< 5.0"
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rspec", "~> 3.0"
  spec.add_development_dependency "rubocop-jekyll", "~> 0.14.0"
end
