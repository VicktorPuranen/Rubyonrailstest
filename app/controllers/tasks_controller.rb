# app/controllers/tasks_controller.rb
class TasksController < ActionController::Base
  layout 'application'
  # GET /tasks (главная страница)
  def index
    # 1. Парсим даты. Если их нет в запросе — берем текущую неделю по умолчанию
    start_date = params[:start_date].present? ? Date.parse(params[:start_date].to_s) : Date.current
    end_date = params[:end_date].present? ? Date.parse(params[:end_date].to_s) : Date.current + 7.days

    # 2. Генерируем сетку календаря через твой сервис
    calendar_tasks = TaskCalendarService.new(start_date, end_date).generate

    # 3. Если передан статус (например, ?status=pending), фильтруем результат
    if params[:status].present?
      calendar_tasks = calendar_tasks.select { |task| task[:status] == params[:status] }
    end

    render json: calendar_tasks, status: :ok
  rescue ArgumentError
    render json: { error: "Некорректный формат даты. Используйте YYYY-MM-DD" }, status: :bad_request
  end

  # GET /tasks/new (страница с формой)
  def new
    @task = Task.new
  end

  # POST /tasks (обработка отправки формы)
  def create
    @task = Task.new(task_params)

    if @task.save
      redirect_to tasks_path, notice: "Задача успешно создана!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def task_params
    params.require(:task).permit(
      :title, 
      :description, 
      :status, 
      :start_date, 
      :recurrence_type, 
      :recurrence_interval,
      :even_odd_type
    )
  end
end