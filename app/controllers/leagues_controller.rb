class LeaguesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_league, only: [:show, :edit, :update, :destroy, :join, :leave]

  def index
    @my_leagues = current_user.leagues
    @public_leagues = League.publicly_visible.where.not(id: @my_leagues.pluck(:id))
  end

  def show
    authorize @league
    @rounds = @league.rounds.order(round_number: :asc)
    @members = @league.league_members.active_members.includes(:user)
  end

  def new
    @league = League.new
  end

  def create
    @league = League.new(league_params)
    @league.admin = current_user

    if @league.save
      # Automatically add the creator as a member
      @league.add_member(current_user)
      redirect_to @league, notice: "League created successfully!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @league
  end

  def update
    authorize @league

    if @league.update(league_params)
      redirect_to @league, notice: "League updated successfully!"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @league
    @league.destroy
    redirect_to leagues_path, notice: "League deleted successfully!"
  end

  def join
    if @league.member?(current_user)
      redirect_to @league, alert: "You are already a member of this league."
    else
      @league.add_member(current_user)
      redirect_to @league, notice: "Successfully joined the league!"
    end
  end

  def leave
    if @league.admin == current_user
      redirect_to @league, alert: "League admin cannot leave the league. Transfer ownership or delete the league instead."
    else
      @league.remove_member(current_user)
      redirect_to leagues_path, notice: "You have left the league."
    end
  end

  private

  def set_league
    @league = League.find(params[:id])
  end

  def league_params
    params.require(:league).permit(
      :name,
      :description,
      :privacy,
      :max_participants,
      :allow_late_submissions
    )
  end
end
