class RoundsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_league
  before_action :set_round, only: [:show, :edit, :update, :destroy]
  before_action :convert_dates_to_datetime, only: [:create, :update]

  def index
    @rounds = @league.rounds.ordered
  end

  def show
    authorize @round

    if @round.results_available?
      @round.award_league_points! unless @round.league_points_awarded?
      @submissions = @round.ranked_submissions
    else
      @submissions = @round.submissions.includes(:user)
    end
  end

  def new
    @round = @league.rounds.new
    authorize @round
  end

  def create
    @round = @league.rounds.new(round_params)
    authorize @round

    if @round.save
      redirect_to league_round_path(@league, @round), notice: "Round created successfully!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @round
  end

  def update
    authorize @round

    if @round.update(round_params)
      redirect_to league_round_path(@league, @round), notice: "Round updated successfully!"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @round
    @round.destroy
    redirect_to @league, notice: "Round deleted successfully!"
  end

  private

  def set_league
    @league = League.find(params[:league_id])
  end

  def set_round
    @round = @league.rounds.find(params[:id])
  end

  def round_params
    params.require(:round).permit(
      :theme,
      :theme_description,
      :submission_start,
      :submission_end,
      :voting_start,
      :voting_end
    )
  end

  def convert_dates_to_datetime
    return unless params[:round]

    [:submission_start, :submission_end, :voting_start, :voting_end].each do |field|
      if params[:round][field].present?
        date_str = params[:round][field]
        # Convert date string to datetime at midnight
        params[:round][field] = Date.parse(date_str).beginning_of_day
      end
    end
  end
end
