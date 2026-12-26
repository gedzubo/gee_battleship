# Temporary: compares two ways of updating open pages. Removed once shooting and chat exist.
class RealTimeExamplesController < InertiaController
  def show
    render inertia: "real_time_examples/show", props: {
      messages: InertiaRails.live("example_messages") { ExampleMessages.all }
    }
  end

  def create
    text = params[:text].to_s.strip.first(200)

    if text.present?
      ExampleMessages.add(text)
      InertiaRails.broadcast("example_messages")
    end

    redirect_to real_time_example_path
  end
end
