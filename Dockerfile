FROM ruby:2.5.9-slim

# Debian Buster is also EOL — pointing to archive mirrors
RUN sed -i 's|http://deb.debian.org/debian|http://archive.debian.org/debian|g' /etc/apt/sources.list && \
    sed -i 's|http://security.debian.org/debian-security|http://archive.debian.org/debian-security|g' /etc/apt/sources.list && \
    sed -i '/buster-updates/d' /etc/apt/sources.list && \
    echo 'Acquire::Check-Valid-Until "false";'; > /etc/apt/apt.conf.d/99no-check-valid-until

# Install system dependencies
RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends --allow-unauthenticated \
      build-essential \
      libsqlite3-dev \
      nodejs \
    && rm -rf /var/lib/apt/lists/*

# Stick with Bundler 1.x for the initial Rails 5 transition phase
RUN gem install bundler -v 1.17.3

WORKDIR /app

COPY Gemfile Gemfile.lock* ./
RUN bundle install --jobs 4 --retry 3

COPY . .

EXPOSE 3000

CMD ["bundle", "exec", "rails", "server", "-b", "0.0.0.0"]