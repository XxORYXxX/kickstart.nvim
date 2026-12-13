-- ============================================================
-- SECTION 33: OWN SNIPPETS FOR THE RARE LANGUAGES
-- friendly-snippets covers the mainstream languages (Rust, Python, TS,
-- Go, C++...), but has NOTHING for the exotic half of your list:
-- Mojo, WGSL, BQN, MiniZinc, ASP, Q#, Lean, Prolog and Racket. There,
-- every piece of boilerplate you do not hand-write is pure gold -- these
-- snippets cover exactly that: file/element skeletons that in those
-- languages get written dozens of times.
--
-- LuaSnip is already configured (Section 11, luasnip preset); only the
-- per-filetype tables are added. Short prefixes and full-word prefixes
-- for those who prefer expanding after a space (blink's super-tab
-- jumps between placeholders with Tab).
-- ============================================================

local ls = require 'luasnip'
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node

-- [[ Mojo ]] (comments like Python; fn/struct with types)
ls.add_snippets('mojo', {
  s('main', {
    t { 'from sys import argv', '', 'def main():', '    ' },
    i(1, 'print("hello Mojo")'),
    t { '', '', 'if __name__ == "__main__":', '    main()' },
  }),
  s('fn', {
    t 'fn ',
    i(1, 'name'),
    t '(',
    i(2, 'x: Int'),
    t ') -> ',
    i(3, 'None'),
    t { ':', '    ' },
    i(0),
  }),
  s('struct', {
    t { '@value', 'struct ' },
    i(1, 'Name'),
    t { ':', '    ' },
    i(2, 'field: Int'),
    t { '', '' },
    i(0),
  }),
  s('pr', {
    t 'print(',
    i(1, 'var'),
    t ')',
  }),
})

-- [[ WGSL ]] (vertex/fragment in pairs + uniforms with bindings)
ls.add_snippets('wgsl', {
  s('vs', {
    t { '@vertex', 'fn vs(' },
    i(1, '@builtin(vertex_index) vi: u32'),
    t { ') -> ' },
    i(2, '@builtin(position) vec4<f32>'),
    t { ' {', '    ' },
    i(0, 'return vec4<f32>(0.0, 0.0, 0.0, 1.0);'),
    t { '', '}' },
  }),
  s('fs', {
    t { '@fragment', 'fn fs(' },
    i(1, 'in: VsOut'),
    t { ') -> ' },
    i(2, '@location(0) vec4<f32>'),
    t { ' {', '    ' },
    i(0, 'return vec4<f32>(1.0, 0.0, 1.0, 1.0);'),
    t { '', '}' },
  }),
  s('struct', {
    t 'struct ',
    i(1, 'Uniforms'),
    t { ' {', '    ' },
    i(2, 'mvp: mat4x4<f32>'),
    t { ',', '};', '' },
    i(0),
  }),
  s('bind', {
    t { '@group(0) @binding(' },
    i(1, '0'),
    t { ') var<uniform> ' },
    i(2, 'uniforms'),
    t ': ',
    i(3, 'Uniforms'),
    t ';',
  }),
})

-- [[ BQN ]] (monadic/dyadic blocks + system import)
ls.add_snippets('bqn', {
  s('fn', {
    t '{ ',
    i(1, '𝕊'),
    t ' ',
    i(2, '𝕩'),
    t { ' ', '' },
    i(0, '  2 × 𝕩'),
    t { '', '}' },
  }),
  s('dyad', {
    t '{ ',
    i(1, '𝕊'),
    t ' ',
    i(2, '𝕨'),
    t ' ',
    i(3, '𝕩'),
    t { ' ', '' },
    i(0, '  𝕨 + 𝕩'),
    t { '', '}' },
  }),
  s('imp', {
    t '•Import "',
    i(1, 'path.bqn'),
    t '"',
  }),
  s('show', {
    t '•Show ',
    i(1, 'val'),
  }),
})

-- [[ MiniZinc ]] (full model + pieces)
ls.add_snippets('minizinc', {
  s('model', {
    t { '% Decision variables', 'var ' },
    i(1, '0..9'),
    t ': ',
    i(2, 'x'),
    t { ';', '', '% Constraints', 'constraint ' },
    i(3, 'true'),
    t { ';', '', '% Objective', 'solve ' },
    i(4, 'satisfy'),
    t { ';', '', 'output ["', '' },
    i(0, 'show(x)'),
    t { '"];' },
  }),
  s('solve', {
    t 'solve ',
    i(1, 'satisfy'),
    t ';',
  }),
  s('constr', {
    t 'constraint ',
    i(1, 'x > 0'),
    t ';',
  }),
  s('pred', {
    t 'predicate ',
    i(1, 'name'),
    t '(',
    i(2, 'x: int'),
    t { ') {', '  ' },
    i(0, 'true'),
    t { '', '}' },
  }),
  s('out', {
    t { 'output ["' },
    i(1, 'solution: \\(x)'),
    t { '"];' },
  }),
})

-- [[ ASP / clingo ]] (rule, fact, show, const)
ls.add_snippets('gringo', {
  s('rule', {
    i(1, 'head'),
    t ' :- ',
    i(2, 'body'),
    t '.',
  }),
  s('fact', {
    i(1, 'fact'),
    t '(',
    i(2, 'arg'),
    t ').',
  }),
  s('show', {
    t '#show ',
    i(1, 'head'),
    t '/',
    i(2, '1'),
    t '.',
  }),
  s('const', {
    t '#const ',
    i(1, 'n'),
    t '=',
    i(2, '10'),
    t '.',
  }),
  s('minim', {
    t '#minimize { ',
    i(1, 'X'),
    t ' : ',
    i(2, 'cond(X)'),
    t ' }.',
  }),
})

-- [[ Q# ]] (QDK v2: top-level statements; and the classic wrapper)
ls.add_snippets('qsharp', {
  s('entry', {
    t { '// QDK v2: top-level statements (no namespace).', '@EntryPoint()', 'operation Main() : Unit {', '    ' },
    i(0, 'Message("hello Q#")'),
    t { '', '}' },
  }),
  s('use', {
    t 'use ',
    i(1, 'q'),
    t ' = Qubit();',
  }),
  s('op', {
    t 'operation ',
    i(1, 'Name'),
    t '(',
    i(2, 'q : Qubit'),
    t ') : ',
    i(3, 'Unit'),
    t { ' {', '    ' },
    i(0),
    t { '', '}' },
  }),
})

-- [[ Lean 4 ]] (theorem with proof, example, import)
ls.add_snippets('lean', {
  s('thm', {
    t 'theorem ',
    i(1, 'name'),
    t ' : ',
    i(2, 'True'),
    t ' := by',
    t { '', '  ' },
    i(0, 'trivial'),
  }),
  s('ex', {
    t 'example : ',
    i(1, 'True'),
    t ' := by',
    t { '', '  ' },
    i(0, 'trivial'),
  }),
  s('imp', {
    t 'import ',
    i(1, 'Mathlib.Tactic'),
  }),
  s('simp', {
    t 'simp [',
    i(1, 'h'),
    t ']',
  }),
})

-- [[ Prolog ]] (predicate with clauses, initialization, dynamic)
ls.add_snippets('prolog', {
  s('main', {
    t { ':- initialization(main).', '', 'main :-', '    ' },
    i(1, 'write("hello"), nl'),
    t { ',', '    halt.' },
  }),
  s('pred', {
    i(1, 'name'),
    t '(',
    i(2, 'X'),
    t { ') :-', '    ' },
    i(0, 'true'),
    t '.',
  }),
  s('dyn', {
    t ':- dynamic ',
    i(1, 'name'),
    t '/',
    i(2, '1'),
    t '.',
  }),
})

-- [[ Racket ]] (module, define, lambda, rackunit test)
ls.add_snippets('racket', {
  s('lang', {
    t { '#lang racket', '', '' },
    i(0, {
      '(define (main)',
      '  (displayln "hello Racket"))',
      '',
      '(main)',
    }),
  }),
  s('def', {
    t '(define (',
    i(1, 'name'),
    t ' ',
    i(2, 'x'),
    t { ')', '  ' },
    i(0),
    t ')',
  }),
  s('lam', {
    t '(lambda (',
    i(1, 'x'),
    t ') ',
    i(2, 'x'),
    t ')',
  }),
  s('test', {
    t '(require rackunit)',
    t { '', '(check-equal? ' },
    i(1, '(f 1)'),
    t ' ',
    i(2, '2'),
    t ')',
  }),
})
