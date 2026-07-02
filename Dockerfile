FROM ruby:3.4.1-slim

# Устанавливаем системные зависимости
RUN apt-get update -qq && apt-get install -y \
    build-essential \
    libpq-dev \
    git \
    curl \
    pkg-config

WORKDIR /app

# Копируем файлы зависимостей и устанавливаем их
COPY Gemfile Gemfile.lock ./
RUN bundle install

COPY . .

EXPOSE 3000

CMD ["bundle", "exec", "rails", "server", "-b", "0.0.0.0"]