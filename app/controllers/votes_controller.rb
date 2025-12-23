class VotesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_round
  before_action :set_vote, only: [:edit, :update]

  def new
    @vote = @round.votes.build(user: current_user)
    @submissions = @round.submissions.where.not(user: current_user).shuffle
    authorize @vote

    # Pre-build vote details for each submission
    @submissions.each do |submission|
      @vote.vote_details.build(submission: submission)
    end
  end

  def create
    @vote = @round.votes.new(vote_params)
    @vote.user = current_user
    authorize @vote

    if @vote.save
      redirect_to league_round_path(@round.league, @round), notice: "Your vote has been submitted!"
    else
      @submissions = @round.submissions.where.not(user: current_user).shuffle
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @vote
    @submissions = @round.submissions.where.not(user: current_user)
  end

  def update
    authorize @vote

    if @vote.update(vote_params)
      redirect_to league_round_path(@round.league, @round), notice: "Your vote has been updated!"
    else
      @submissions = @round.submissions.where.not(user: current_user)
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_round
    @round = Round.find(params[:round_id])
  end

  def set_vote
    @vote = @round.votes.find_by!(user: current_user)
  end

  def vote_params
    params.require(:vote).permit(
      vote_details_attributes: [:id, :submission_id, :points, :rank]
    )
  end
end
