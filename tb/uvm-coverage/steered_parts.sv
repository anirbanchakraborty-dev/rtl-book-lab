// A recipe for the traffic, and the two parts that follow it while the test runs.
`include "uvm_macros.svh"

package steered_parts;
  import uvm_pkg::*;
  import calc_items::*;
  import calc_parts::*;
  import calc_envs::*;
  import calc_tests::*;
  import calc_coverage::*;

  // listing:recipe
  class recipe extends uvm_object;
    `uvm_object_utils(recipe)

    int unsigned corner = 1;  // weight of 0 and of 255, each other value has weight 1
    int unsigned products = 30;  // out of a hundred questions
    int unsigned longest_gap = 3;
    int unsigned taking = 67;  // percentage of the cycles with a ready receiver

    function new(string name = "recipe");
      super.new(name);
    endfunction
  endclass
  // end:recipe

  // listing:question
  // A question whose random choice follows the recipe.
  class recipe_question extends question;
    `uvm_object_utils(recipe_question)

    recipe how;  // set before randomize is called

    constraint mix {
      times dist {1 := how.products, 0 := 100 - how.products};
      a dist {0 := how.corner, [1 : 254] := 1, 255 := how.corner};
      b dist {0 := how.corner, [1 : 254] := 1, 255 := how.corner};
      gap <= how.longest_gap;
    }

    function new(string name = "recipe_question");
      super.new(name);
    endfunction
  endclass
  // end:question

  // listing:sequence
  class recipe_sequence extends question_sequence;
    `uvm_object_utils(recipe_sequence)

    recipe how;

    function new(string name = "recipe_sequence");
      super.new(name);
      count = 50;
    endfunction

    virtual task body();
      for (int i = 0; i < count; i++) begin
        recipe_question wish = recipe_question::type_id::create("wish");
        wish.how = how;
        start_item(wish);
        if (wish.randomize() with {tag == i[3:0];} == 0)
          `uvm_fatal("RANDOM", "the constraints contradict each other")
        finish_item(wish);
      end
    endtask
  endclass
  // end:sequence

  // listing:taker
  class recipe_taker extends answer_taker;
    `uvm_component_utils(recipe_taker)

    recipe how;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if (!uvm_config_db#(recipe)::get(this, "", "how", how))
        `uvm_fatal("RECIPE", "no recipe was set for this taker")
    endfunction

    virtual task run_phase(uvm_phase phase);
      forever begin
        @(wires.watch);
        wires.out_ready <= $urandom_range(1, 100) <= how.taking;
      end
    endtask
  endclass
  // end:taker

endpackage
