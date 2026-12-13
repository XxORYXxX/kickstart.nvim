-- ============================================================
-- SECTION 34: :Skel -- NEW FILE TEMPLATES
-- Natural companion of the snippets (Section 33): a snippet expands
-- an element INSIDE a file; :Skel writes the COMPLETE skeleton of the
-- newly created file, for languages whose starting boilerplate is fixed.
-- It only acts on EMPTY buffers (in one with content it warns and
-- touches nothing) -- there is no way to step on work by accident.
--
--   :e solution.mzn  ->  :Skel  ->  model var/constraint/solve/output
--   :e kernel.wgsl   ->  :Skel  ->  pair of shaders with a struct
-- ============================================================

local SKELETONS = {
  mojo = [[
from sys import argv


def main():
    print("hello Mojo")


if __name__ == "__main__":
    main()
]],

  wgsl = [[
struct Uniforms {
    mvp: mat4x4<f32>,
    time: f32,
};

@group(0) @binding(0) var<uniform> uniforms: Uniforms;

@vertex
fn vs(@builtin(vertex_index) vi: u32) -> @builtin(position) vec4<f32> {
    let x = f32(vi & 1u);
    let y = f32(vi >> 1u);
    return vec4<f32>(x, y, 0.0, 1.0);
}

@fragment
fn fs() -> @location(0) vec4<f32> {
    return vec4<f32>(1.0, 0.5, 0.8, 1.0);
}
]],

  bqn = [[
# hello BQN: system modules are imported with •Import
sum ← +´

•Show sum 1‿2‿3
]],

  minizinc = [[
% MiniZinc model
var 0..9: x;
var 0..9: y;

constraint x < y;

solve satisfy;

output ["x=", show(x), " y=", show(y)];
]],

  qsharp = [[
// QDK v2: top-level statements (no namespace or wrappers)
@EntryPoint()
operation Main() : Unit {
    use q = Qubit();
    Message("hello Q#");
    Reset(q);
}
]],

  lean = [[
import Mathlib.Tactic

theorem hello (n : Nat) : n + 0 = n := by
  simp
]],

  prolog = [[
:- initialization(main).

main :-
    write('hello Prolog'), nl,
    halt.
]],

  gringo = [[
% Minimal ASP program
p(X) :- q(X), not r(X).

q(1).
q(2).

#show p/1.
]],

  racket = [[
#lang racket

(define (main)
  (displayln "hello Racket"))

(main)
]],

  kotlin = [[
fun main() {
    println("hello Kotlin")
}
]],

  swift = [[
import Foundation

print("hello Swift")
]],

  zig = [[
const std = @import("std");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const stdout = std.io.getStdOut().writer();
    try stdout.print("hello Zig\n", .{});
    _ = allocator; // use the allocator when you need memory
}
]],

  julia = [[
function main()
    println("hello Julia")
end

if abspath(PROGRAM_FILE) == @__FILE__
    main()
end
]],

  python = [[
def main() -> None:
    print("hello Python")


if __name__ == "__main__":
    main()
]],

  go = [[
package main

import "fmt"

func main() {
        fmt.Println("hello Go")
}
]],

  elixir = [[
defmodule Hello do
  def run do
    IO.puts("hello Elixir")
  end
end

Hello.run()
]],

  haskell = [[
main :: IO ()
main = putStrLn "hello Haskell"
]],

  ocaml = [[
let () = print_endline "hello OCaml"
]],

  scala = [[
@main def hello(): Unit =
  println("hello Scala")
]],

  nim = [[
echo "hello Nim"
]],

  rust = [[
fn main() {
    println!("hello Rust");
}
]],
}

vim.api.nvim_create_user_command('Skel', function()
  local ft = vim.bo.filetype
  local tpl = SKELETONS[ft]
  if not tpl then
    vim.notify(('Skel: no template for "%s" (available: %s)'):format(ft, table.concat(vim.tbl_keys(SKELETONS), ', ')), vim.log.levels.INFO)
    return
  end
  -- Guard: empty buffers only. line('$') > 1 or a first line with
  -- content means something is written.
  if vim.fn.line '$' > 1 or vim.fn.getline(1) ~= '' then
    vim.notify('Skel: buffer is not empty -- nothing touched', vim.log.levels.WARN)
    return
  end
  vim.api.nvim_buf_set_lines(0, 0, -1, false, vim.split(tpl, '\n', { plain = true }))
  vim.cmd 'normal! G' -- cursor at the end of the skeleton
end, { desc = 'Insert the language template for the buffer (if empty)' })
