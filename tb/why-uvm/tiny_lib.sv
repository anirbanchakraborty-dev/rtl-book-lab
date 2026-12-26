// A library in the style of UVM, cut down to the five things that every testbench needs.
package tiny_lib;

  typedef enum {
    NOTE,
    WARNING,
    ERROR
  } level_t;

  // listing:part
  class part;
    string     name;
    part       parent;
    part       children[      $];
    static int busy               = 0;
    static int said    [level_t];

    function new(string name, part parent);
      this.name   = name;
      this.parent = parent;
      if (parent != null) parent.children.push_back(this);
    endfunction

    virtual function void build();
    endfunction

    virtual function void connect();
    endfunction

    virtual task run();
    endtask
    // end:part

    // listing:say
    function string path();
      return (parent == null) ? name : {parent.path(), ".", name};
    endfunction

    function void say(level_t level, string text);
      said[level]++;
      if (level != NOTE || $test$plusargs("notes") != 0)
        $display("%-7s %8t %s: %s", level.name(), $time, path(), text);
    endfunction
    // end:say

    // listing:walk
    function void build_all();
      build();
      foreach (children[i]) children[i].build_all();
    endfunction

    function void connect_all();
      foreach (children[i]) children[i].connect_all();
      connect();
    endfunction

    task start_all();
      fork
        run();
      join_none
      foreach (children[i]) children[i].start_all();
    endtask
    // end:walk

    // listing:lifetime
    task live();
      busy = 0;
      said.delete();
      build_all();
      connect_all();
      start_all();
      repeat (2000) begin
        #50;
        if (busy == 0) break;
      end
      #50;
      if (busy != 0) say(ERROR, $sformatf("%0d jobs are unfinished at the time limit", busy));
      disable fork;
    endtask
    // end:lifetime
  endclass

  // listing:recipes
  virtual class recipe;
    pure virtual function part make(string name, part parent);
  endclass

  class recipe_for #(
      type KIND = part
  ) extends recipe;
    virtual function part make(string name, part parent);
      KIND made = new(name, parent);
      return made;
    endfunction
  endclass

  class recipe_book;
    static recipe pages[string];
    static string instead[string];

    static function void add(string kind, recipe page);
      pages[kind] = page;
    endfunction

    static function void replace(string kind, string other);
      instead[kind] = other;
    endfunction

    static function part make(string kind, string name, part parent);
      if (instead.exists(kind)) kind = instead[kind];
      if (!pages.exists(kind)) $fatal(1, "there is no recipe for %s", kind);
      return pages[kind].make(name, parent);
    endfunction
  endclass
  // end:recipes

  // listing:shelf
  class shelf #(
      type THING = int
  );
    static THING things[string];

    static function void put(string label, THING thing);
      things[label] = thing;
    endfunction

    static function THING get(string label);
      if (!things.exists(label)) $fatal(1, "nothing on the shelf is labelled %s", label);
      return things[label];
    endfunction
  endclass
  // end:shelf

endpackage
