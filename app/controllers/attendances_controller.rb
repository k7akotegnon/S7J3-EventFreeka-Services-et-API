class AttendancesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_event

  def new
    # Page de paiement Stripe
  end

  def create
    @amount = @event.price * 100 # Stripe gère les centimes

    customer = Stripe::Customer.create({
      email: params[:stripeEmail],
      source: params[:stripeToken],
    })

    charge = Stripe::Charge.create({
      customer: customer.id,
      amount: @amount,
      description: 'Participation à un événement',
      currency: 'eur',
    })

    Attendance.create(user: current_user, event: @event, stripe_customer_id: customer.id)
    flash[:success] = "Participation validée !"
    redirect_to event_path(@event)

  rescue Stripe::CardError => e
    flash[:error] = e.message
    render :new
  end

  def index
    # Seul le créateur peut voir la liste [5]
    if current_user != @event.administrator
      redirect_to root_path, alert: "Accès refusé"
    end
    @participants = @event.participants
  end

  private

  def set_event
    @event = Event.find(params[:event_id])
  end
end
