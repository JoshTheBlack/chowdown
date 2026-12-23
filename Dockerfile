# Chowdown runtime: Ruby + the locked gems, nothing else.
# The site itself is NOT baked in: mount it at /srv/jekyll (read-only is fine)
# and Jekyll rebuilds within seconds whenever a file there changes.

ARG RUBY_VERSION=3.4

FROM ruby:${RUBY_VERSION}-alpine AS build
RUN apk add --no-cache build-base
WORKDIR /build
COPY Gemfile Gemfile.lock ./
RUN bundle config set --local deployment false \
 && bundle install --jobs 4 --retry 3 \
 && rm -rf /usr/local/bundle/cache \
 && find /usr/local/bundle/gems \( -name '*.c' -o -name '*.h' -o -name '*.o' -o -name 'Makefile' \
      -o -name 'mkmf.log' -o -name '*.md' -o -path '*/spec/*' -o -path '*/test/*' \) -type f -delete \
 && find /usr/local/bundle/gems -type d -empty -delete

FROM ruby:${RUBY_VERSION}-alpine
LABEL org.opencontainers.image.source="https://github.com/JoshTheBlack/chowdown" \
      org.opencontainers.image.description="Chowdown recipe site (Jekyll), live-reloading from a mounted folder"
# libstdc++/libgcc: eventmachine's compiled extension links against them.
RUN apk add --no-cache libstdc++ libgcc tzdata
COPY --from=build /usr/local/bundle /usr/local/bundle
COPY Gemfile Gemfile.lock /app/
COPY docker/entrypoint.sh /usr/local/bin/chowdown
ENV BUNDLE_GEMFILE=/app/Gemfile \
    HOME=/tmp \
    JEKYLL_ENV=production
WORKDIR /srv/jekyll
EXPOSE 4000
USER 99:100
ENTRYPOINT ["/usr/local/bin/chowdown"]
