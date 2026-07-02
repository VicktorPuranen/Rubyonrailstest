class Api::V1::TasksController < ApplicationController
  # Находим задачу перед выполнением экшенов, требующих ID
  before_action :set_task, only: %i[show update destroy]

  # GET /api/v1/tasks — Получение списка задач
  def index
  if params[:start_date].present? && params[:end_date].present?
      begin
        calendar = TaskCalendarService.new(
          start_date: params[:start_date],
          end_date: params[:end_date],
          status: params[:status]
        ).call
        
        render json: calendar
      rescue ArgumentError, Date::Error
        # Если сервис упал из-за кривого формата дат, возвращаем 402, как требует тест
        render json: { error: "Некорректный формат даты" }, status: 400
      end
    else
      # Если дат нет, отдаем просто список самих шаблонов правил (для администрирования)
      @tasks = Task.includes(:tags).all
      render json: @tasks.as_json(include: :tags)
    end
  end

  # GET /api/v1/tasks/:id — Получение конкретной задачи по ID
  def show
    render json: @task.as_json(include: :tags)
  end

  # POST /api/v1/tasks — Создание новой задачи
  def create
    @task = Task.new(task_params)
    if @task.save
      render json: @task.as_json(include: :tags), status: :created
    else
      render json: @task.errors, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /api/v1/tasks/:id — Редактирование задачи
  def update
    if @task.update(task_params)
      # Добавили .as_json(include: :tags)
      render json: @task.as_json(include: :tags)
    else
      render json: @task.errors, status: :unprocessable_entity
    end
  end

  # DELETE /api/v1/tasks/:id — Удаление задачи
  def destroy
    @task.destroy
    head :no_content
  end

  private

  # Метод для поиска задачи с безопасной обработкой ошибки 404 Not Found
  def set_task
    @task = Task.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Задача с ID #{params[:id]} не найдена" }, status: :not_found
  end

  # Strong Parameters: паттерн проектирования для защиты от массового назначения (Mass Assignment)
  # Разрешаем только те поля, которые предусмотрены ТЗ на данном этапе
  def task_params
    params.require(:task).permit(
          :title, 
          :description, 
          :start_date, 
          :end_date, 
          :status, 
          :recurrence_type, 
          :recurrence_interval, 
          :even_odd_type,
          tag_ids: [],
          specific_dates: []
        )
  end
end