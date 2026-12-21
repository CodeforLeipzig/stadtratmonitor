# ~~~~~~~~~~~~~~~~~~~~~
# ~~~ TEST IMAGE ~~~
# ~~~~~~~~~~~~~~~~~~~~~

FROM localhost:5000/stadtratmonitor/base:latest

RUN bundle config without reset_dummy_group
RUN bundle install --prefer-local

WORKDIR /

EXPOSE 3000
CMD bundle exec puma -C /app/config/puma.rb
