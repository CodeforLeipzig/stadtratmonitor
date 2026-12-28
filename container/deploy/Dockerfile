# ~~~~~~~~~~~~~~~~~~~~
# ~~~ DEPLOY IMAGE ~~~~
# ~~~~~~~~~~~~~~~~~~~~

FROM localhost:5000/stadtratmonitor/base:latest

# Production runtime settings, so the image runs standalone.
ENV RAILS_ENV=production \
    RACK_ENV=production \
    RAILS_SERVE_STATIC_FILES=true \
    BUNDLE_WITHOUT="development test"

WORKDIR /app

# Bake the application code into the image. .dockerignore keeps .env,
# node_modules and local build artifacts out of the build context.
# public/stylesheets and public/javascripts are symlinks to
# app/assets/builds, which is populated below.
COPY . /app/

# Build the frontend assets inside the image (sass requires Node >= 20.19).
RUN yarn install --frozen-lockfile \
    && yarn build \
    && yarn build:css \
    && rm -rf node_modules

# Writable locations for the unprivileged runtime user; /data is the
# mount point for the persistent SQLite volume.
RUN mkdir -p /data /app/log /app/tmp && chown -R srm:srm /app /data

USER srm
EXPOSE 3000
CMD bundle exec puma -C /app/config/puma.rb
