-- ============================================================
-- SECTION 46: SNIPPETS -- asm, SystemVerilog, Nim, Zig
-- friendly-snippets has NOTHING for these four (verified in its
-- repo: neither assembler nor SystemVerilog nor Nim nor Zig), and
-- Section 33 covered other rare ones. Here is the boilerplate that
-- really repeats in each one: program skeletons, syntax pieces and (in
-- SV) the always blocks that are THE 80% of the language.
--
-- Registered under 'asm' (GAS, .s/.S) and 'nasm' (.nasm) separately --
-- they are different syntaxes (AT&T vs Intel) and the snippets share
-- nothing beyond the idea.
-- ============================================================

local ls = require 'luasnip'
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node

-- [[ GAS (.s/.S -- Linux's AT&T syntax) ]]
ls.add_snippets('asm', {
  s('start', {
    t { '.section .text', '.globl _start', '_start:', '    ' },
    i(1, 'movq $60, %rax    # syscall exit'),
    t { '', '    xorq %rdi, %rdi    # return code 0', '    syscall', '' },
    i(0, '# more code above the exit'),
  }),
  s('fn', {
    i(1, 'name'),
    t { ':', '    pushq %rbp', '    movq %rsp, %rbp', '    ' },
    i(0, 'body'),
    t { '', '    movq %rbp, %rsp', '    popq %rbp', '    ret' },
  }),
  s('dat', {
    t { '.section .data', '' },
    i(1, 'label'),
    t ': .',
    i(2, 'quad'),
    t ' ',
    i(3, '0'),
  }),
  s('bss', {
    t { '.section .bss', '' },
    i(1, 'buffer'),
    t ': .',
    i(2, 'zero'),
    t ' ',
    i(3, '64'),
  }),
  s('cal', {
    t '    call ',
    i(1, 'printf'),
    t { '', '    # the result is left in %rax (and rdx for 128-bit)' },
  }),
})

-- [[ NASM (.nasm -- sintaxis Intel) ]]
ls.add_snippets('nasm', {
  s('start', {
    t { 'section .text', 'global _start', '_start:', '    ' },
    i(1, 'mov rax, 60        ; syscall exit'),
    t { '', '    xor rdi, rdi        ; return code 0', '    syscall', '' },
    i(0, '; more code above the exit'),
  }),
  s('dat', {
    t { 'section .data', '' },
    i(1, 'msg'),
    t ' db ',
    i(2, '"hello", 10'),
    t { '', '' },
    i(3, 'len'),
    t ' equ $ - ',
    i(4, 'msg'),
  }),
  s('bss', {
    t { 'section .bss', '' },
    i(1, 'buf'),
    t ' resb ',
    i(2, '64'),
  }),
  s('sysw', {
    -- write(1, msg, len) on Linux x86_64: the usual register trio
    t { '    mov rax, 1         ; syscall write', '    mov rdi, 1         ; stdout', '    lea rsi, [' },
    i(1, 'msg'),
    t { ']', '    mov rdx, ' },
    i(2, 'len'),
    t { '', '    syscall' },
  }),
})

-- [[ SystemVerilog -- module with parameters, always_ff/comb, testbench ]]
ls.add_snippets('systemverilog', {
  s('module', {
    t 'module ',
    i(1, 'name'),
    t { ' #(', '    parameter ' },
    i(2, 'W'),
    t { ' = 8', ') (', '    input  logic clk,', '    input  logic rst_n,', '    ' },
    i(3, 'input  logic [W-1:0] in'),
    t { ',', '    ' },
    i(4, 'output logic [W-1:0] out'),
    t { ');', '', '    ' },
    i(0, 'body'),
    t { '', 'endmodule' },
  }),
  s('ff', {
    t 'always_ff @(posedge ',
    i(1, 'clk'),
    t ' or negedge ',
    i(2, 'rst_n'),
    t { ') begin', '    if (!' },
    i(3, 'rst_n'),
    t { ') begin', '        ' },
    i(4, "out <= '0;"),
    t { '', '    end else begin', '        ' },
    i(0, 'out <= in;'),
    t { '', '    end', 'end' },
  }),
  s('comb', {
    t { 'always_comb begin', '    ' },
    i(0, 'out = in;'),
    t { '', 'end' },
  }),
  s('logic', {
    t 'logic [',
    i(1, 'W-1'),
    t ':0] ',
    i(2, 'name'),
    t ';',
  }),
  s('tb', {
    t 'module ',
    i(1, 'name'),
    t { '_tb;', '', '    logic clk = 0;', '    logic rst_n = 0;', '    ' },
    i(2, 'logic [7:0] in, out;'),
    t { '', '', '    ' },
    i(3, 'module'),
    t { ' dut (.*);', '', '    always #5 clk = ~clk;', '', '    initial begin', '        $dumpfile("' },
    i(4, 'tb.vcd'),
    t { '");', '        $dumpvars(0, ' },
    i(5, 'name'),
    t { '_tb);', '        rst_n = 0;', '        #12 rst_n = 1;', '        ' },
    i(0, '$display("listo"); $finish;'),
    t { '', '    end', 'endmodule' },
  }),
})

-- [[ Nim -- the compiled one that reads like Python ]]
ls.add_snippets('nim', {
  s('proc', {
    t 'proc ',
    i(1, 'name'),
    t '*(',
    i(2, 'x: int'),
    t '): ',
    i(3, 'int'),
    t { ' =', '    ' },
    i(0, 'x'),
  }),
  s('type', {
    t { 'type', '  ' },
    i(1, 'Name'),
    t { '* = object', '    ' },
    i(0, 'field: int'),
  }),
  s('main', {
    t { 'proc main() =', '    ' },
    i(0, 'echo "hello Nim"'),
    t { '', '', 'main()' },
  }),
  s('when', {
    t 'when ',
    i(1, 'isMainModule'),
    t { ':', '    ' },
    i(0, 'main()'),
  }),
  s('for', {
    t 'for ',
    i(1, 'i'),
    t ' in 0..<',
    i(2, 'n'),
    t { ':', '    ' },
    i(0, 'echo i'),
  }),
  s('iter', {
    t 'iterator ',
    i(1, 'name'),
    t '*(',
    i(2, 'n: int'),
    t { '): int =', '    for i in 0..<n:', '        yield i' },
  }),
})

-- [[ Zig -- tests, errors and structs, the daily bread ]]
ls.add_snippets('zig', {
  s('test', {
    t 'test ',
    i(1, '"describe the intent"'),
    t { ' {', '    ' },
    i(0, 'try std.testing.expect(true);'),
    t { '', '}' },
  }),
  s('fn', {
    t 'fn ',
    i(1, 'name'),
    t '(',
    i(2, 'a: u32'),
    t ') ',
    i(3, 'u32'),
    t { ' {', '    ' },
    i(0, 'return a;'),
    t { '', '}' },
  }),
  s('str', {
    t 'const ',
    i(1, 'Name'),
    t { ' = struct {', '    ' },
    i(0, 'field: u32,'),
    t { '', '};' },
  }),
  s('try', {
    i(1, 'variable'),
    t ' = try ',
    i(2, 'function()'),
    t ';',
  }),
  s('catch', {
    i(1, 'value'),
    t ' = ',
    i(2, 'function()'),
    t ' catch ',
    i(3, 'return error.Unexpected'),
    t ';',
  }),
  s('errdefer', {
    t { 'errdefer {', '    ' },
    i(0, 'std.log.warn("limpiando", .{});'),
    t { '', '}' },
  }),
})
