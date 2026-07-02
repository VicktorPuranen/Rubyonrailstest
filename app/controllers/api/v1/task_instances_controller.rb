# app/controllers/api/v1/task_instances_controller.rb
module Api
  module V1
    class TaskInstancesController < ApplicationController
      # POST /api/v1/task_instances
      def create
        # Ищем существующее исключение на эту дату или готовим создание нового
        @task_instance = TaskInstance.find_or_initialize_by(
          task_id: task_instance_params[:task_id],
          occurrence_date: task_instance_params[:occurrence_date]
        )

        if @task_instance.update(task_instance_params)
          render json: @task_instance, status: :ok
        else
          render json: { errors: @task_instance.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def task_instance_params
        params.require(:task_instance).permit(
          :task_id,
          :occurrence_date,
          :status,
          :overridden_title,
          :overridden_description,
          :rescheduled_at
        )
      end
    end
  end
end