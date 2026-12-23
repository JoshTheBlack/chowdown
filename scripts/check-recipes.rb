#!/usr/bin/env ruby
# Checks every recipe against the baseline format (see readme.md, "Recipe format").
# Usage: ruby scripts/check-recipes.rb [site-root] [file ...]   Exit 1 on any error.
require "yaml"
require "date"

root = ARGV.shift || Dir.pwd
files = ARGV.empty? ? Dir.glob(File.join(root, "_recipes", "*.md")).sort : ARGV
nutrients = YAML.safe_load(File.read(File.join(root, "_data", "nutrients.yml")))
required_nutrients = nutrients.select { |_, v| v["required"] }.keys

REQUIRED = %w[layout title date image tags categories yield prepTime cookTime nutrition ingredients directions]
KNOWN = REQUIRED + %w[imagecredit source cuisine diet restTime restLabel totalTime components]
COURSES = %w[Breakfast Main Side Salad Soup Bread Sauce Dessert Drink Snack Appetizer]

errors = 0
files.each do |path|
  problems = []
  raw = File.read(path, encoding: "UTF-8")
  problems << "Windows line endings" if raw.include?("\r")
  problems << "tab characters" if raw.include?("\t")
  m = raw.match(/\A---\n(.*?)\n---\n(.*)\z/m)
  if !m
    problems << "no front matter"
  else
    begin
      fm = YAML.safe_load(m[1], permitted_classes: [Date]) || {}
    rescue => e
      fm = {}
      problems << "YAML: #{e.message.lines.first.strip}"
    end
    body = m[2].strip
    REQUIRED.each { |k| problems << "missing #{k}" unless fm.key?(k) && !fm[k].nil? && fm[k] != "" }
    (fm.keys - KNOWN).each { |k| problems << "unknown field #{k}" }
    problems << "layout must be recipe" unless fm["layout"] == "recipe"
    problems << "date must be YYYY-MM-DD" if fm["date"] && !fm["date"].is_a?(Date)
    if fm["image"]
      problems << "image not found: #{fm['image']}" unless File.exist?(File.join(root, "images", fm["image"].to_s))
    end
    %w[tags categories diet].each do |k|
      next unless fm.key?(k)
      v = fm[k]
      if !v.is_a?(Array) || v.empty? || v.any? { |x| !x.is_a?(String) || x.strip.empty? }
        problems << "#{k} must be a non-empty list"
      end
    end
    if fm["tags"].is_a?(Array)
      bad = fm["tags"].reject { |t| t =~ /\A[a-z0-9]+(-[a-z0-9]+)*\z/ }
      problems << "tags must be lowercase-with-dashes: #{bad.join(', ')}" unless bad.empty?
    end
    if fm["categories"].is_a?(Array)
      bad = fm["categories"] - COURSES
      problems << "unknown course #{bad.join(', ')} (use #{COURSES.join(', ')})" unless bad.empty?
    end
    problems << "cuisine must be text" if fm.key?("cuisine") && !fm["cuisine"].is_a?(String)
    %w[prepTime cookTime restTime totalTime].each do |k|
      next unless fm.key?(k)
      problems << "#{k} must be whole minutes" unless fm[k].is_a?(Integer) && fm[k] >= 0
    end
    problems << "restLabel needs restTime" if fm.key?("restLabel") && !fm.key?("restTime")
    if fm.key?("source")
      s = fm["source"]
      if !s.is_a?(Hash) || s["name"].to_s.strip.empty? || s["url"].to_s !~ %r{\Ahttps?://}
        problems << "source needs name and an http(s) url"
      end
    end
    if fm.key?("imagecredit") && fm["imagecredit"].to_s !~ %r{\Ahttps?://}
      problems << "imagecredit must be an http(s) url"
    end
    n = fm["nutrition"]
    if n.is_a?(Hash)
      required_nutrients.each { |k| problems << "nutrition missing #{k}" unless n.key?(k) }
      (n.keys - nutrients.keys - ["estimated"]).each { |k| problems << "unknown nutrient #{k}" }
      n.each do |k, v|
        next if %w[servingSize estimated].include?(k)
        problems << "nutrition #{k} must be a number" unless v.is_a?(Numeric) && v >= 0
      end
    elsif fm.key?("nutrition")
      problems << "nutrition must be a map"
    end
    %w[ingredients directions].each do |k|
      v = fm[k]
      next unless fm.key?(k)
      if !v.is_a?(Array) || v.none? { |x| x.is_a?(String) && !x.start_with?("# ", "## ") }
        problems << "#{k} must be a list with at least one item"
      elsif v.any? { |x| !x.is_a?(String) || x.strip.empty? }
        problems << "#{k} has empty or non-text items"
      end
    end
    problems << "components are folded into recipes now; use # sections" if fm.key?("components")
    problems << "missing intro text" if body.empty?
    problems << "HTML/script in text" if raw =~ /<\s*(script|iframe|style|object|embed)\b/i
  end
  unless problems.empty?
    errors += 1
    puts "#{File.basename(path)}:"
    problems.each { |p| puts "  - #{p}" }
  end
end
puts errors.zero? ? "OK: #{files.size} recipes" : "#{errors} of #{files.size} recipes have problems"
exit(errors.zero? ? 0 : 1)
