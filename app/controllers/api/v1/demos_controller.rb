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
  end
end
