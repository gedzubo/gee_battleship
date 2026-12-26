# Temporary: shows the grid on a Vue page. Replaced by the match page.
class VueExamplesController < InertiaController
  def show
    render inertia: "vue_examples/show", props: { rows: ("A".."J").to_a, columns: (1..10).to_a }
  end
end
