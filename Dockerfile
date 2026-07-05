FROM ruby:2.7.8-slim


# Install system dependencies
RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends --allow-unauthenticated \
      build-essential \
      libsqlite3-dev \
      nodejs \
    && rm -rf /var/lib/apt/lists/*

# Stick with Bundler 2.4.x which is compatible with Ruby 2.7
RUN gem install bundler -v 2.4.22

WORKDIR /app

COPY Gemfile Gemfile.lock* ./
RUN bundle install --jobs 4 --retry 3

COPY . .

EXPOSE 3000

CMD ["bundle", "exec", "rails", "server", "-b", "0.0.0.0"]