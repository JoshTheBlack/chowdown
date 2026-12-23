#!/bin/sh
# Serve the mounted site and rebuild on change.
# Settings can come from the environment instead of _config.yml:
#   SITE_TITLE, SITE_DESCRIPTION, SITE_EMAIL, SITE_URL,
#   SITE_TWITTER_USERNAME, SITE_GITHUB_USERNAME
set -e

overrides=/tmp/_config.env.yml
ruby -ryaml -e '
  map = { "SITE_TITLE" => "title", "SITE_DESCRIPTION" => "description",
          "SITE_EMAIL" => "email", "SITE_URL" => "url",
          "SITE_TWITTER_USERNAME" => "twitter_username",
          "SITE_GITHUB_USERNAME" => "github_username" }
  h = {}
  map.each { |env, key| v = ENV[env]; h[key] = v if v && !v.empty? }
  File.write(ARGV[0], h.to_yaml)
' "$overrides"

exec bundle exec jekyll serve \
  --source /srv/jekyll \
  --destination /tmp/site \
  --config /srv/jekyll/_config.yml,"$overrides" \
  --disable-disk-cache \
  --host 0.0.0.0 --port 4000 \
  "$@"
