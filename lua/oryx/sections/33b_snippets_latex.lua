-- ============================================================
-- SECTION 33B: LATEX SNIPPETS -- ENGLISH ONLY
-- friendly-snippets ships a generic latex.json (111 assorted utility
-- snippets); here are the environments you actually spend your day in,
-- with labels ready for cleveref (if your preamble does not use
-- cleveref, change \cref to \ref when expanding).
-- Every snippet in this file is English. The set is the
-- standard amsthm one (13): thm lemma defn proof eq align cases
-- itemize enumerate fig tab sec cref -- it works for any document with
-- \newtheorem{theorem}... in its preamble. A document that still wants
-- Spanish environments gets them from ITS preamble
-- (\newtheorem{teorema}...), as it always did; copying one of these
-- snippets and renaming the environment is three lines of work.
-- Triggers do not collide with friendly latex.json (it already uses
-- "item": hence itemize/enumerate here).
-- ============================================================

local ls = require 'luasnip'
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node

ls.add_snippets('tex', {
  -- [[ ENGLISH SET ]] (standard amsthm names)
  s({ trig = 'thm', dscr = 'theorem with optional name' }, {
    t { '\\begin{theorem}[', '' },
    i(1, 'optional name'),
    t { ']', '  ' },
    i(0),
    t { '', '\\end{theorem}' },
  }),
  s({ trig = 'lemma', dscr = 'lemma' }, {
    t { '\\begin{lemma}', '  ' },
    i(0),
    t { '', '\\end{lemma}' },
  }),
  s({ trig = 'defn', dscr = 'definition' }, {
    t { '\\begin{definition}[', '' },
    i(1, 'Term'),
    t { ']', '  ' },
    i(0),
    t { '', '\\end{definition}' },
  }),
  s({ trig = 'proof', dscr = 'proof' }, {
    t { '\\begin{proof}', '  ' },
    i(0),
    t { '', '\\end{proof}' },
  }),

  -- Display math
  s({ trig = 'eq', dscr = 'equation with label' }, {
    t { '\\begin{equation}', '  ' },
    i(1, 'x = y'),
    t { '', '  \\label{eq:', '' },
    i(2, 'label'),
    t { '}', '\\end{equation}' },
  }),
  s({ trig = 'align', dscr = 'align with label' }, {
    t { '\\begin{align}', '  ' },
    i(1, 'a &= b \\\\'),
    t { '', '  \\label{eq:', '' },
    i(2, 'label'),
    t { '}', '\\end{align}' },
  }),
  s({ trig = 'cases', dscr = 'cases environment' }, {
    t { '\\begin{cases}', '  ' },
    i(1, 'x, & \\text{if } x > 0 \\\\'),
    t { '', '  -x, & \\text{if } x \\le 0', '\\end{cases}' },
  }),

  -- Document structures
  s({ trig = 'itemize', dscr = 'tight itemize' }, {
    t { '\\begin{itemize}[nosep]', '  \\item ' },
    i(0),
    t { '', '\\end{itemize}' },
  }),
  s({ trig = 'enumerate', dscr = 'tight enumerate' }, {
    t { '\\begin{enumerate}[nosep]', '  \\item ' },
    i(0),
    t { '', '\\end{enumerate}' },
  }),
  s({ trig = 'fig', dscr = 'figure with caption and label' }, {
    t { '\\begin{figure}[htbp]', '  \\centering', '  \\includegraphics[width=' },
    i(1, '0.8'),
    t { '\\linewidth]{', '' },
    i(2, 'figures/image'),
    t { '}', '  \\caption{', '' },
    i(3, 'Description'),
    t { '}', '  \\label{fig:', '' },
    i(4, 'label'),
    t { '}', '\\end{figure}' },
  }),
  s({ trig = 'tab', dscr = 'booktabs table with caption and label' }, {
    t { '\\begin{table}[htbp]', '  \\centering', '  \\caption{', '' },
    i(1, 'Description'),
    t { '}', '  \\label{tab:', '' },
    i(2, 'label'),
    t { '}', '  \\begin{tabular}{', '' },
    i(3, 'lll'),
    t { '}', '    \\toprule', '    ' },
    i(4, 'a & b & c \\\\'),
    t { '', '    \\midrule', '    ' },
    i(5, '1 & 2 & 3 \\\\'),
    t { '', '    \\bottomrule', '  \\end{tabular}', '\\end{table}' },
  }),

  -- Writing utilities
  s({ trig = 'sec', dscr = 'section with label' }, {
    t '\\section{',
    i(1, 'Title'),
    t { '}', '\\label{sec:', '' },
    i(2, 'label'),
    t '} ',
  }),
  s({ trig = 'cref', dscr = 'cleveref reference' }, {
    t '\\cref{',
    i(1, 'eq:label'),
    t '}',
  }),
})
