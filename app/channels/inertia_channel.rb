# Tells Vue pages that a live prop has changed. Inertia subscribes to it by itself.
class InertiaChannel < ApplicationCable::Channel
  include InertiaRails::LiveChannel

  # Something may have changed while the page was loading.
  after_subscribe -> { transmit({ "__inertia" => { "event" => "refresh" } }) }, unless: :subscription_rejected?
end
