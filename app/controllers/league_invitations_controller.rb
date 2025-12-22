class LeagueInvitationsController < ApplicationController
  before_action :authenticate_user!

  def show
    @league = League.find_by!(invite_code: params[:invite_code])

    if @league.member?(current_user)
      redirect_to @league, notice: "You are already a member of this league."
    else
      @league.add_member(current_user)
      redirect_to @league, notice: "Successfully joined #{@league.name}!"
    end
  rescue ActiveRecord::RecordNotFound
    redirect_to leagues_path, alert: "Invalid invite code."
  end
end
