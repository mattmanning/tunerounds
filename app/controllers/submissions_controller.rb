class SubmissionsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_round
  before_action :set_submission, only: [:show, :edit, :update, :destroy]

  def new
    @submission = @round.submissions.new
    authorize @submission
  end

  def create
    @submission = @round.submissions.new(submission_params)
    @submission.user = current_user
    authorize @submission

    if @submission.save
      redirect_to league_round_path(@round.league, @round), notice: "Song submitted successfully!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @submission
  end

  def update
    authorize @submission

    if @submission.update(submission_params)
      redirect_to league_round_path(@round.league, @round), notice: "Submission updated successfully!"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @submission
    @submission.destroy
    redirect_to league_round_path(@round.league, @round), notice: "Submission removed."
  end

  private

  def set_round
    @round = Round.find(params[:round_id])
  end

  def set_submission
    @submission = @round.submissions.find(params[:id])
  end

  def submission_params
    params.require(:submission).permit(
      :song_url,
      :source_type,
      :title,
      :artist,
      :album,
      :album_art_url,
      :personal_note,
      :audio_file,
      :album_art
    )
  end
end
