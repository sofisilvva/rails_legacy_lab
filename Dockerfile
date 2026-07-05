FROM ruby:2.3.8-slim

# Debian Stretch is EOL — point apt to the archive mirrors and allow unauthenticated
# packages (expired GPG keys are unavoidable for EOL distributions)
RUN sed -i 's|http://deb.debian.org/debian|http://archive.debian.org/debian|g' /etc/apt/sources.list && \
    sed -i 's|http://security.debian.org/debian-security|http://archive.debian.org/debian-security|g' /etc/apt/sources.list && \
    sed -i '/stretch-updates/d' /etc/apt/sources.list && \
    echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99no-check-valid-until

# Install system dependencies
RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends --allow-unauthenticated \
      build-essential \
      libsqlite3-dev \
      nodejs \
    && rm -rf /var/lib/apt/lists/*

# Install Bundler 1.x (required for Rails 4.2 compatibility)
RUN gem install bundler -v 1.17.3

WORKDIR /app

# Install gems (cached layer)
COPY Gemfile Gemfile.lock* ./
RUN bundle install --jobs 4 --retry 3

# Copy application code
COPY . .

EXPOSE 3000

CMD ["bundle", "exec", "rails", "server", "-b", "0.0.0.0"]
