class Api::V1::DemosController < ApplicationController
  before_action :authenticate_user!

  def index
    live_submissions = Submission.where(status: "live").as_json(
        only: [ :s_id, :title, :version ],
        include: {
          genres: { only: [ :id, :name ] },
          platforms: { only: [ :id, :name ] }
        }
      )

    render json: {
      data: live_submissions,
      message: "Successfully loaded submissions"
    }, status: :ok
  end

  def show
    submission = Submission
                 .includes(:genres, :platforms)
                 .find_by(s_id: params[:id], status: "live")

    if submission
      render json: {
        data: submission.as_json(
          only: [ :s_id, :title, :description, :demo_url, :status, :version, :created_at ],
          include: {
            genres: { only: [ :id, :name ] },
            platforms: { only: [ :id, :name ] }
          }
        ),
        message: "Successfully loaded demo"
      }, status: :ok
    else
      render json: {
        message: "Demo not found",
        errors: [ submission.errors.full_messages ]
      }, status: :not_found
    end
  end
end
