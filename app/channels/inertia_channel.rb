# Tells Vue pages that a live prop has changed. Inertia subscribes to it by itself.
class InertiaChannel < ApplicationCable::Channel
  include InertiaRails::LiveChannel
end
