// One sequence for a single input, and three plans that direct all four inputs.
`include "uvm_macros.svh"

package arbiter_plans;
  import uvm_pkg::*;
  import stream_items::*;
  import stream_sequences::*;
  import arbiter_parts::*;

  // listing:paced
  // Random words with a chosen range of idle cycles before each.
  class paced_sequence extends word_sequence;
    `uvm_object_utils(paced_sequence)

    int words = 1;
    int shortest = 0;
    int longest = 0;

    function new(string name = "paced_sequence");
      super.new(name);
    endfunction

    virtual task body();
      repeat (words) begin
        stream_item item = stream_item::type_id::create("item");
        start_item(item);
        item.data = 8'($urandom);
        item.gap  = $urandom_range(longest, shortest);
        finish_item(item);
        sent++;
      end
    endtask
  endclass
  // end:paced

  // listing:base
  virtual class arbiter_plan extends uvm_sequence;
    `uvm_declare_p_sequencer(arbiter_sequencer)

    int planned = 0;  // words of all inputs

    function new(string name = "arbiter_plan");
      super.new(name);
    endfunction

    // Sends words at one input and returns when the last one is accepted.
    virtual task send(int number, int words, int shortest, int longest);
      paced_sequence child = paced_sequence::type_id::create("child");
      child.words    = words;
      child.shortest = shortest;
      child.longest  = longest;
      planned += words;
      child.start(p_sequencer.inputs[number], this);
    endtask
  // end:base

  // listing:all
    // The same at all inputs at once. Returns when the slowest is done.
    virtual task send_all(int words, int shortest, int longest);
      for (int i = 0; i < INPUTS; i++)
        fork
          automatic int number = i;
          send(number, words, shortest, longest);
        join_none
      wait fork;
    endtask
  endclass
  // end:all

  // listing:apart
  // Four inputs that know nothing of each other.
  class apart_plan extends arbiter_plan;
    `uvm_object_utils(apart_plan)

    function new(string name = "apart_plan");
      super.new(name);
    endfunction

    virtual task body();
      send_all(60, 8, 14);
    endtask
  endclass
  // end:apart

  // listing:meeting
  // One word at every input in the same cycle. The next round begins when all are through.
  class meeting_plan extends arbiter_plan;
    `uvm_object_utils(meeting_plan)

    int rounds = 60;

    function new(string name = "meeting_plan");
      super.new(name);
    endfunction

    virtual task body();
      repeat (rounds) send_all(1, 0, 0);
    endtask
  endclass
  // end:meeting

  // listing:crowd
  // Three inputs without a pause, and one that has a word only now and then.
  class crowd_plan extends arbiter_plan;
    `uvm_object_utils(crowd_plan)

    function new(string name = "crowd_plan");
      super.new(name);
    endfunction

    virtual task body();
      for (int quiet = 0; quiet < INPUTS; quiet++)
        fork
          send(quiet, 5, 6, 10);
          send((quiet + 1) % INPUTS, 40, 0, 0);
          send((quiet + 2) % INPUTS, 40, 0, 0);
          send((quiet + 3) % INPUTS, 40, 0, 0);
        join
    endtask
  endclass
  // end:crowd
endpackage
