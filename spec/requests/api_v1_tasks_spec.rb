# spec/requests/api_v1_tasks_spec.rb
require 'swagger_helper'

RSpec.describe 'API V1 Tasks', type: :request do

  path '/api/v1/tasks' do

    get 'Получить список задач' do
      tags 'Задачи'
      produces 'application/json'
      
      # Объявляем параметры для Swagger UI
      parameter name: :start_date, in: :query, type: :string, description: 'Фильтр с даты (YYYY-MM-DD)', required: false
      parameter name: :end_date, in: :query, type: :string, description: 'Фильтр по дату (YYYY-MM-DD)', required: false
      parameter name: :status, in: :query, type: :string, description: 'Фильтр по статусу (pending, completed, cancelled)', required: false

      # Задаем дефолтные значения параметров для самого теста RSpec
      let(:start_date) { '2026-06-30' }
      let(:end_date) { '2026-07-07' }
      let(:status) { 'pending' }

      response '200', 'Список задач успешно получен' do
        run_test!
      end

      response '400', 'Некорректный формат даты' do
        # Тестируем обработку ошибок, которую мы написали в контроллере (rescue ArgumentError)
        let(:start_date) { 'invalid-date' }
        let(:end_date) { '2026-07-07' }
        let(:status) { nil }
        
        # Меняем ожидаемый статус ответа на 400 (Bad Request)
        run_test! do |response|
          expect(response.status).to eq(400)
        end
      end
    end

    post 'Создать новую задачу' do
      tags 'Задачи'
      consumes 'application/json'
      produces 'application/json'
      
      parameter name: :task, in: :body, schema: {
        type: :object,
        properties: {
          title: { type: :string, example: 'Провести обход' },
          description: { type: :string, example: 'Обход пациентов в палате №3' },
          status: { type: :string, example: 'pending' },
          start_date: { type: :string, example: '2026-06-30' },
          recurrence_type: { type: :string, example: 'daily' },
          recurrence_interval: { type: :integer, example: 1 }
        },
        required: ['title', 'status', 'start_date']
      }

      # Передаем валидные данные для успешного теста
      let(:task) do
        {
          title: 'Провести обход',
          status: 'pending',
          start_date: '2026-06-30',
          recurrence_type: 'daily',
          recurrence_interval: 1
        }
      end

      response '201', 'Задача успешно создана' do
        run_test!
      end

      response '422', 'Ошибка валидации данных' do
        # Передаем невалидные данные (без title), чтобы проверить ошибку
        let(:task) { { status: 'pending', start_date: '2026-06-30' } }
        run_test!
      end
    end
  end
end